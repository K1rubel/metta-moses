;; A DemeSpace is an atomspace for one deme. It holds a population of program
;; instances with the same representation but different knob settings, along with
;; their scores: one (mkRep ...), one (mkSInstSet ...), one (mkDemeId ...) and
;; one (mkRowFilter ...), the rows that the deme is scored on (() = all rows).

;; Reset a DemeSpace to its initial state, with an empty instance set.
(= (initDemeSpace $demeSpace $rep $id $rowFilter)
   (let* (($_clear (clearSpace $demeSpace))
          ($_rep (add-atom $demeSpace $rep))
          ($_set (add-atom $demeSpace (mkSInstSet ())))
          ($_id (add-atom $demeSpace $id))
          ($_rows (add-atom $demeSpace (mkRowFilter $rowFilter))))
     $demeSpace))

;; createDeme creates a DemeSpace with an empty instance set for each deme id.
;;             $nDeme --      number of demes to create
;;             $demeIds --    list of deme ids (cons ...)
;;             $exemplar --   the exemplar tree which the demes are going to be based on
;;             $table    --   table of input data
;;             $algo     --   the chosen feature selection algo
;;             $pruneExemplar     --   prune the exemplar or not
;;             $enforcedFts  --   tuple of enforced features to sample during feature selection, if any, as (arg selection-probability) pairs
;;             $scorerType --  the feature-set scorer type
;;             returns ↠ tuple of DemeSpaces
;; (: createDeme (-> Number (List DemeId) (Tree $a) (ITable $a) Symbol Bool Expression Symbol Expression)) 
(= (createDeme $nDeme $demeIds $exemplar (mkITable $table $labels) $algo $pruneExemplar $enforcedFts $scorerType)
      (let* 
            (
                  ((mkDemeId $firstDemeId) (List.head $demeIds))
                  ($featureSelectionDeme
                    (py-call (demeSpaceName.featureSelectionDemeSpaceName $firstDemeId)))
                  ($_init (initDemeSpace $featureSelectionDeme (mkRep () ()) (mkDemeId ()) ()))
                  ($candidateReps
                    (createRepresentation $nDeme $exemplar (mkITable $table $labels) $algo $pruneExemplar $enforcedFts $scorerType $featureSelectionDeme))
                  ($reps (expandableRepresentations $candidateReps))
                  (($demeReps $rowFilters)
                    (subsampleDemes $reps (ITable.rowCount $table) (nSubsampleDemesOrZero)))
            ) 
            (createDemeSpaces $demeIds $demeReps $rowFilters)
      ) 
)

;; Action createDeme: the action/perception vocabularies come as arguments
;; (5-ary: no collision with the 8-arg boolean clause above). The params
;; are read once, at the deme boundary in expand-deme.metta.
;;             $nDeme --       number of demes to create
;;             $demeIds --     list of deme ids (cons ...)
;;             $exemplar --    the exemplar tree which the demes are going to be based on
;;             $actions --     tuple of domain action symbols (knob vocabulary)
;;             $perceptions -- tuple of perception symbols (may be ())
;;             returns ↠ tuple of DemeSpaces
;; (: createDeme (-> Number (List DemeId) (Tree $a) Expression Expression Expression))
(= (createDeme $nDeme $demeIds $exemplar $actions $perceptions)
      (let $reps (createRepresentation $nDeme $exemplar $actions $perceptions)
            (createDemeSpaces $demeIds $reps)))

;; Classic C++ MOSES discards every representation whose field set is empty,
;; regardless of the scoring domain. An empty MeTTa disc map is equivalent:
;; there is no coordinate that an optimizer can vary.
(= (representationExpandable
      (mkRep (mkKbMap (mkDscMp $mmp)) $tree))
   (> (MultiMap.length $mmp) 0))
(= (representationExpandable
      (mkRep (mkKbMap $dscKbMp (mkDscMp $mmp)) $tree))
   (> (MultiMap.length $mmp) 0))

;; Filter each randomized representation independently.  Some random builds
;; of the same exemplar can expose knobs while others expose none, so rejecting
;; an exemplar by tree shape would incorrectly throw useful demes away.
(= (expandableRepresentations $representations)
   (filter-atom $representations $rep
     (representationExpandable $rep)))

;; The configured number of subsample demes, or 0 when subsampling is off
(= (nSubsampleDemesOrZero)
   (if (isParamAbove nSubsampleDemes 1) (param nSubsampleDemes) 0))

;; Classic deme_expander::create_demes with deme subsampling ($n > 1): each
;; representation gets $n demes, and each deme gets a row filter from a new
;; random row split of that representation. Returns (reps rowFilters), one
;; entry per deme. Without subsampling, no random number is drawn.
;; (: subsampleDemes (-> (List Representation) Number Number ((List Representation) (List (List Bool)))))
(= (subsampleDemes $reps $rowCount $n)
   (if (> $n 1)
       (let* (
              ($demeReps (List.flatten (map-atom $reps $rep (List.repeat $n $rep))))
              ($rowFilters
                (List.flatten
                  (map-atom $reps $rep
                    (map-atom (subsampleByRow $rowCount $n) $ignoredRows
                      (rowFilter $rowCount $ignoredRows)))))
             )
         ($demeReps $rowFilters))
       ($reps (List.repeat (List.length $reps) ()))))

;; Classic deme_expander::subsample_by_row (deme_expander.cc:120): shuffle the
;; row indices and cut them into $n parts of floor($rowCount / $n) rows. Part j
;; holds the rows that subsample deme j ignores. Leftover rows are never ignored.
;; (: subsampleByRow (-> Number Number (List (List Number))))
(= (subsampleByRow $rowCount $n)
   (let* (
          ($shuffled (shuffle (genList 0 (- $rowCount 1)) ()))
          ($partSize (floor-math (/ $rowCount $n)))
         )
     (map-atom (genList 0 (- $n 1)) $j
       (List.takeNFrom (* $j $partSize) $partSize $shuffled))))

;; Store each expandable representation and its initial state in a DemeSpace.
;; A rep that is not expandable still uses up its id (the action path does not
;; pre-filter), so pair the ids with the reps before the filter.
;; The 2-argument form scores every deme on all rows.
(= (createDemeSpaces $demeIds $reps)
   (createDemeSpaces $demeIds $reps (List.repeat (List.length $reps) ())))
(= (createDemeSpaces $demeIds $reps $rowFilters)
   (let* (
          ($triples (List.zip (List.zip $reps $rowFilters) $demeIds))
          ($expandable
            (filter-atom $triples (($rep $rowFilter) $demeId) (representationExpandable $rep)))
         )
     (map-atom $expandable (($rep $rowFilter) $demeId)
       (createDemeSpace $rep $demeId $rowFilter))))

(= (createDemeSpace $rep (mkDemeId $id) $rowFilter)
   (let $demeSpace (py-call (demeSpaceName.demeSpaceName $id))
     (initDemeSpace $demeSpace $rep (mkDemeId $id) $rowFilter)))
