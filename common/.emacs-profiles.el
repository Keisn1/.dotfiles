;; your custom or vanilla emacs profile
;; 
(
 ("doom" . ((user-emacs-directory . "~/.config/.doom-emacs")
            (server-name . "main")
            (env . (("DOOMDIR" . "~/.config/doom")))))

 ("default" . ((user-emacs-directory . "~/.config/.doom-emacs")
               (server-name . "main")
               (env . (("DOOMDIR" . "~/.config/doom")))))

 ;; vanilla emacs - use with: emacs --with-profile gnu

 ("gnu" . ((user-emacs-directory . "~/.config/.emacs")
           (server-name . "emacs"))))

