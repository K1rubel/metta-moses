!(import! &self ../../../deme/demeSpaceName.py)
!(import! &self ../../../moses-imports)

;; Build a zero coefficient for a single regression feature.
;; $depth -- Number of trits reserved for the coefficient.
;; Returns: The representation of 0 * x.
(= (neighborTestRep $depth)
   (representation (mkTree (mkNode c_mul) ((continLeafTree 0) (continLeafTree x))) 1.0 2.0 $depth))

;; Classic vary_n_knobs at f88ccd327. Extend, flip or remove the last move.
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (neighborTestRep 3)) (mkInst (0 2 1)) 1)
              ((mkInst (1 0 0)) (mkInst (2 0 0))))
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (neighborTestRep 3)) (mkInst (2 1 0)) 1)
              ((mkInst (2 1 1)) (mkInst (2 1 2)) (mkInst (2 2 0)) (mkInst (2 0 0)) (mkInst (1 1 0))))
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (neighborTestRep 3)) (mkInst (2 1 2)) 1)
              ((mkInst (2 1 1)) (mkInst (2 1 0)) (mkInst (2 2 2)) (mkInst (1 1 2))))
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (neighborTestRep 3)) (mkInst (3 0 0)) 1)
              (mkCEvalError "InvalidInstance"))

;; Classic counts four information bits for two continuous knobs of any depth.
;; Returns: A two-knob sum with two trits per knob.
(= (twoKnobRep)
   (representation (mkTree (mkNode c_add) ((continLeafTree 0) (continLeafTree 1))) 1.0 2.0 2))

!(assertEqual (let (mkRep (mkKbMap $map) $tree) (twoKnobRep)
                ((estimateNeighborhood 1 $map) (estimateNeighborhood 2 $map)))
              (8 6))

;; Measured with classic vary_n_knobs at f88ccd327, including removal of both moves.
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (neighborTestRep 3)) (mkInst (2 1 0)) 2)
              ((mkInst (2 2 1)) (mkInst (2 2 2)) (mkInst (1 1 1)) (mkInst (1 1 2))
               (mkInst (1 2 0)) (mkInst (1 0 0)) (mkInst (0 0 0))))
!(assertEqual (generateAllInNeighborhoodForContin (continFieldSchema (twoKnobRep)) (mkInst (0 0 0 0)) 1)
              ((mkInst (0 0 1 0)) (mkInst (0 0 2 0)) (mkInst (1 0 0 0)) (mkInst (2 0 0 0))))

;; Moves after Stop have no effect. Store both offspring as one canonical instance.
!(assertEqual
   (let* (($deme (createDemeSpace (neighborTestRep 3) (mkDemeId "continuous-crossover")))
          ($a (initInstScore (mkInst (2 0 1))))
          ($b (initInstScore (mkInst (2 0 2)))))
     (mergeOffspring $deme ($a) ($b) ()))
   ((mkSInstSet ((initInstScore (mkInst (2 0 0))))) 1))

;; Each draw extends the first knob and flips or removes the last move of the second.
!(assertEqual
   (let* (((mkRep $map $tree) (twoKnobRep))
          ($samples (sampleFromNeighborhood 6 2 $map (mkInst (0 0 1 2))))
          ($allowed ((mkInst (1 0 1 0)) (mkInst (2 0 1 0)) (mkInst (1 0 1 1)) (mkInst (2 0 1 1)))))
     ((size-atom $samples) (filter-atom $samples $row (not (once (is-member $row $allowed))))))
   (6 ()))
