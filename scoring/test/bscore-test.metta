!(import! &self ../../utilities/general-helpers)
!(import! &self ../../utilities/list-methods)
!(import! &self ../../utilities/tree)

!(import! &self ../fitness)
!(import! &self ../boolean-ops)
!(import! &self ../bscore)


;; Test Types and type constructors    ;;; Fix: type system not working in peTTa 
;; !(assertEqual
;;     (let $a (mkBScore (cons 1 (cons 0 (cons 2 ())))) (get-type $a)) 
;;     BehavioralScore
;;  )
; !(assertEqual
;    (let $a (mkITable (cons (cons 1 (cons 0 (cons 2 ()))) ()) (cons A (cons B (cons C ())))) (get-type $a))
;    (ITable Number))
; !(assertEqual
;    (let $a (mkTruthTableBScore 1 0.2 (mkITable (cons (cons 1 (cons 0 (cons 2 ()))) ()) (cons A (cons B (cons C ()))))) (get-type $a))
;    (TruthTableBScore Number))
; !(assertEqual
;    (let $a (createTruthTableBScore 0.2 (mkITable (cons (cons 1 (cons 0 (cons 2 ()))) ()) (cons A (cons B (cons C ()))))) (get-type $a))
;    (TruthTableBScore Number))

!(assertEqual
   (createTruthTableBScore 0.2 (mkITable (cons (cons 1 ())
                                         (cons (cons 0 ())
                                         (cons (cons 2 ()) ()))) (cons A (cons B (cons C ())))))
   (mkTruthTableBScore 0.2 1 (mkITable (cons (cons 1 ())
                                       (cons (cons 0 ())
                                       (cons (cons 2 ()) ()))) (cons A (cons B (cons C ()))))))

;; Test Score Tree Helper Function test to replace all occurences of a given variable with a truth value
;; Boolean expressions ride under quote/let: this file loads boolean-ops'
;; AND/OR/NOT eval clauses, so a bare tuple at a call site would compile
;; as a call instead of data.
!(let* (($in (quote (AND A B (OR A B (NOT A))))) ($exp (quote (AND True B (OR True B (NOT True))))))
   (assertEqual (replaceVarWithTruth (True A) $in) $exp))
!(let* (($in (quote (AND A B (OR A B (NOT A))))) ($exp (quote (AND A False (OR A False (NOT A))))))
   (assertEqual (replaceVarWithTruth (False B) $in) $exp))

;; Test Score Tree Helper function to replace all occurences of all variables with their corresponding truth values
!(let* (($in (quote (AND A B (OR A B (NOT A))))) ($exp (quote (AND True False (OR True False (NOT True))))))
   (assertEqual (replaceVarsWithTruth ((cons A (cons B ())) $in) (cons True (cons False ()))) $exp))
!(let* (($in (quote (AND A B (OR A B (NOT A))))) ($exp (quote (AND False True (OR False True (NOT False))))))
   (assertEqual (replaceVarsWithTruth ((cons A (cons B ())) $in) (cons False (cons True ()))) $exp))

;; Test Score Tree function, given a boolean expression and tree should return a behavioral score
!(let $cand (quote (OR A B))
   (assertEqual
     (scoreTree (mkITable (cons (cons True (cons True ()))
                          (cons (cons False (cons True ()))
                          (cons (cons False (cons True ())) ())))
                          (cons A (cons B (cons O ()))))
                (buildTree $cand) &bscoreCache)
     (mkBScore (cons -1 (cons 0 ())))))

!(let $cand (quote (AND A B))
   (assertEqual
     (scoreTree (mkITable (cons (cons True (cons True ()))
                          (cons (cons False (cons True ()))
                          (cons (cons False (cons True ())) ())))
                                     (cons A (cons B (cons O ()))))
                (buildTree $cand) &bscoreCache)
     (mkBScore (cons 0 (cons 0 ())))))

;; Test sumBScore
!(assertEqual (sumBScore (mkBScore (cons 1 (cons 2 (cons 0 (cons 1 ())))))) 4)

;; Test Truth table bscore helper functions
!(assertEqual 
   (bestPossibleScore 
          (mkTruthTableBScore 0.2 1 (mkITable (cons (cons 1 ())
                                              (cons (cons 0 ())
                                              (cons (cons 2 ()) ()))) (cons A (cons B (cons C ()))))))
   (mkBScore (cons 0 ())))
!(assertEqual 
   (worstPossibleScore (mkTruthTableBScore 0.2 1 (mkITable (cons (cons 1 ())
                                                           (cons (cons 0 ())
                                                           (cons (cons 2 ()) ()))) (cons A (cons B (cons C ()))))))
   (mkBScore (cons -1 ())))
!(assertEqual 
   (minImprove (mkTruthTableBScore 0.2 1 (mkITable (cons (cons 1 ())
                                                   (cons (cons 0 ())
                                                   (cons (cons 2 ()) ()))) (cons A (cons B (cons C ()))))))
   0.5
 )

;; Test Behavioral composite score helper functions
!(assertEqual
   (bestPossibleScore (mkBCScore (mkTruthTableBScore 0.2 2 (mkITable (cons (cons 1 (cons 0 ()))
                                                                     (cons (cons 0 (cons 0 ()))
                                                                     (cons (cons 2 (cons 1 ())) ()))) (cons A (cons B (cons C ())))))))
   0
 )
!(assertEqual
   (worstPossibleScore (mkBCScore (mkTruthTableBScore 0.2 2 (mkITable (cons (cons 1 (cons 0 ()))
                                                                      (cons (cons 0 (cons 0 ()))
                                                                      (cons (cons 2 (cons 1 ())) ()))) (cons A (cons B (cons C ())))))))
   -2
 )
!(assertEqual
   (minImprove (mkBCScore (mkTruthTableBScore 0.2 2 (mkITable (cons (cons 1 (cons 0 ()))
                                                              (cons (cons 0 (cons 0 ()))
                                                              (cons (cons 2 (cons 1 ())) ()))) (cons A (cons B (cons C ())))))))
   0.5
 )

;; Test Helper function to compare two elements and return a score
!(assertEqual (compareAndScore A B) -1)
!(assertEqual (compareAndScore A A) 0)

;; Row filter for deme subsampling (Classic ignore_rows / remove_rows).
!(assertEqual (rowFilter 4 (1 3)) (True False True False))
!(assertEqual (rowFilter 3 ()) (True True True))
!(assertEqual (keepRows (0 -1 -1 0) ()) (0 -1 -1 0))
!(assertEqual (keepRows (0 -1 -1 0) (True False True False)) (0 -1))

;; scoreTree evaluates on the full table and drops the filtered rows.
;; Tree X on X = (T F T F), Z = (T T F F): full score (0 -1 -1 0).
;; The labels X and Z are new in this file, so no cached column is reused.
!(let $cand (quote X)
   (assertEqual
     (let $_ (change-state! &rowFilter (rowFilter 4 (1)))
       (scoreTree (mkITable ((True False True False) (True True False False)) (X Z))
                  (buildTree $cand) &bscoreCache))
     (mkBScore (0 -1 0))))
!(let $cand (quote X)
   (assertEqual
     (let $_ (change-state! &rowFilter ())
       (scoreTree (mkITable ((True False True False) (True True False False)) (X Z))
                  (buildTree $cand) &bscoreCache))
     (mkBScore (0 -1 -1 0))))
