!(import! &self ../../deme/demeSpaceName.py)
!(import! &self ../../moses-imports)

;; Restore the caller's settings when these tests share a PeTTa session.
!(change-state! &savedRegressionParams
  (map-atom (problem complexityRatio maxEvals continErrorType bestScore inputFile targetFeature
             continTable continDepth maxGen genCount maxCandOutput) $key ($key (param $key))))

;; Classic f88ccd327 on the five demo rows, with -r 0 -g 0 -m 0 -z 2 -x 1 -t 1 -V 1.
;; The seed predicts zero. Its raw score is the negative sum of squared targets.
!(try-apply-flag --problem=linear)
!(try-apply-flag --complexityRatio=2)
!(assertEqual (isLinearRegression) True)
!(assertEqual (collapse (problemContext))
  (((mkContinCtx (mkContinData (mkITable ((-2.0 -1.0 0.0 1.0 2.0)) (x)) (-3.0 -1.0 1.0 3.0 5.0) 5)
                 squared_error 0.5)
    ((mkExemplar (mkTree (mkNode 0.0) ()) (mkDemeId "1")
                 (mkCscore -45.0 1 0.5 0.0 -45.5) (mkBScore (-9.0 -1.0 -1.0 -9.0 -25.0))))
    0)))

;; Classic reports zero deme evaluations after seed setup and returns the scored seed.
!(try-apply-flag --maxEvals=0)
!(assertEqual (moses) (FinalResult ((0.0 -45.0))))
!(try-apply-flag --problem=sr)
!(assertEqual (isLinearRegression) False)
!(assertEqual (moses) (FinalResult ((0.0 -44.0))))

;; Classic --it-abs-err 1 produces -13 on the affine table. Keep the raw stopping target separate.
!(try-apply-flag --problem=linear)
!(try-apply-flag --continErrorType=abs_error)
!(try-apply-flag --bestScore=-1)
!(assertEqual
  (let ($context ((mkExemplar $tree $id $score $behavior)) $target) (problemContext)
    ($score $behavior $target))
  ((mkCscore -13.0 1 0.5 0.0 -13.5) (mkBScore (-3.0 -1.0 -1.0 -3.0 -5.0)) -1))

;; The first CSV column is the target. Classic scores the two targets of 3 at -18.
!(try-apply-flag --continErrorType=squared_error)
!(try-apply-flag --inputFile=scoring/test/fixtures/regression.csv)
!(try-apply-flag --targetFeature=target)
!(assertEqual (moses) (FinalResult ((0.0 -18.0))))
!(set-param continTable (mkITable ((0 1) (2 3)) (x y)))
!(assertEqual (problemContext) (mkCEvalError "BothContinuousCSVAndInMemoryTableConfigured"))
!(set-param inputFile "")
!(assertEqual (moses) (FinalResult ((0.0 -13.0))))

!(set-param continTable ())
;; The shared CSV loader infers Boolean columns for integer zeros and ones.
;; The numeric scorer rejects these columns until the representation supports classic impulse.
!(set-param inputFile input.csv)
!(set-param targetFeature "")
!(assertEqual (resolveContinTable ())
   (mkITable ((False False True True) (False True False True) (False True True False)) (a b o)))
!(assertEqual (problemContext) (mkCEvalError "InvalidTable"))
!(set-param inputFile "")


;; A single expansion must improve on the zero seed. Measured on PeTTa with the affine demo.
!(try-apply-flag --maxGen=1)
!(try-apply-flag --maxEvals=80)
!(try-apply-flag --maxCandOutput=1)
!(try-apply-flag --bestScore=0)
!(assertEqual (let (FinalResult (($tree $score))) (moses) $score) 0.0)

;; Reject invalid settings before creating a deme.
!(try-apply-flag --continErrorType=unknown)
!(assertEqual (problemContext) (mkCEvalError "InvalidContext"))
!(try-apply-flag --continErrorType=squared_error)
!(try-apply-flag --continDepth=0)
!(assertEqual (problemContext) (mkCEvalError "InvalidContinSpec"))
!(try-apply-flag --continDepth=5)
!(try-apply-flag --maxGen=bad)
!(assertEqual (problemContext) (mkCEvalError "InvalidContinuousRunLimits"))

!(map-atom (get-state &savedRegressionParams) ($key $value) (set-param $key $value))
