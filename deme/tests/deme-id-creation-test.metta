!(import! &self ../../utilities/general-helpers)
!(import! &self ../../utilities/list-methods)
!(import! &self ../deme-id-creation)

; Test cases -- createDemeIds
!(assertEqual (createDemeIds 0 1) (cons (mkDemeId (numStr 1)) ()))  ;; changed to use numStr for type mismatch handling
!(assertEqual (createDemeIds 0 2) (cons (mkDemeId (1 . 0)) (cons (mkDemeId (1 . 1)) ())))
!(assertEqual (createDemeIds 0 3) (cons (mkDemeId (1 . 0)) (cons (mkDemeId (1 . 1)) (cons (mkDemeId (1 . 2)) ()))))

; Test cases -- createDemeIds with deme subsampling (classic demeID_t(expansion, i, j))
!(assertEqual (createDemeIds 0 1 1) (cons (mkDemeId (numStr 1)) ()))
!(assertEqual (createDemeIds 1 2 0) ((mkDemeId (2 . 0)) (mkDemeId (2 . 1))))
;; Classic passes the expansion count with no +1 here (deme_expander.cc:393).
!(assertEqual (createDemeIds 0 1 2) ((mkDemeId (0 . 0 . 0)) (mkDemeId (0 . 0 . 1))))
!(assertEqual (createDemeIds 2 2 3)
   ((mkDemeId (2 . 0 . 0)) (mkDemeId (2 . 0 . 1)) (mkDemeId (2 . 0 . 2))
    (mkDemeId (2 . 1 . 0)) (mkDemeId (2 . 1 . 1)) (mkDemeId (2 . 1 . 2))))
