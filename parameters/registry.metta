;; ============================================================
;;  Parameter accessor functions.
;;
;;  (param $name)            -> current value of $name, or () if
;;                              the parameter has never been set.
;;  (set-param $name $value) -> replaces any existing value for
;;                              $name with $value, returns $value.
;;
;;  Defaults are populated by parameters/defaults.metta.
;;  CLI overrides are applied by parameters/cli.metta.
;; ============================================================

;; Look up a parameter by name.
(= (param $name)
   (let $results (collapse (match &params ($name $val) $val))
        (if (== $results ())
            ()
            (car-atom $results))))

;; True when parameter $name holds a number above $limit. An unset parameter
;; (a file that loads the registry but not the defaults) gives False.
;; (: isParamAbove (-> Symbol Number Bool))
(= (isParamAbove $name $limit)
   (let $value (param $name)
     (if (== (get-type $value) Number) (> $value $limit) False)))

;; Replace any existing entry for $name with $newVal.
;; If no prior entry exists, this still installs the new value.
;; Calling remove-atom with an unbound second slot retracts every
;; matching atom in the space, which keeps the registry single-valued
;; even if duplicate atoms ever sneak in.
(= (set-param $name $newVal)
   (let* (
          ($_  (remove-atom &params ($name $oldVal)))
          ($__ (add-atom    &params ($name $newVal)))
         )
        $newVal))
