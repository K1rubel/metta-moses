;; Classic MOSES creates one deme per expansion unless dynamic feature
;; selection is enabled (n_demes defaults to 1). The expansion count starts
;; at 0 (moses_statistics in moses_params.h).

;; Number to string conversion
(= (numStr $n) (py-call (str $n)))
;; A DemeId wraps a string such as "1" or a pair expression ($nExpansion . $i).

;; createDemeIds -- creates the deme ids for one deme expansion
;;          $nExpansion -- the number of expansions done so far
;;          $nDeme      -- the number of demes to spawn
;; (: createDemeIds (-> Number Number (List DemeId)))
(= (createDemeIds $nExpansion $nDeme)
    (if (> $nDeme 1)
        (demeIdList (+ $nExpansion 1) (- $nDeme 1))
        (let $demeId (mkDemeId (numStr (+ $nExpansion 1))) ($demeId))))

;; With deme subsampling ($nSubsample > 1), breadth-first deme $i gets the ids
;; ($nExpansion . $i . $j) for j in 0 .. $nSubsample - 1, as classic
;; demeID_t(n_expansions, i, j) (deme_expander.cc:393). Classic adds 1 to the
;; expansion count for the other ids (:154-156) but not for these. The ids of
;; one breadth-first deme are adjacent in the list.
;; (: createDemeIds (-> Number Number Number (List DemeId)))
(= (createDemeIds $nExpansion $nDeme $nSubsample)
    (if (> $nSubsample 1)
        (List.flatten
          (map-atom (genList 0 (- $nDeme 1)) $i
            (map-atom (genList 0 (- $nSubsample 1)) $j
              (mkDemeId ($nExpansion . $i . $j)))))
        (createDemeIds $nExpansion $nDeme)))

;; demeIdList -- creates the deme ids ($nExpansion . 0) .. ($nExpansion . $nDeme)
(= (demeIdList $nExpansion $nDeme)
    (map-atom (genList 0 $nDeme) $i (mkDemeId ($nExpansion . $i))))
