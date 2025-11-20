;;; infisical.el --- Integration with infisical secret manager -*- lexical-binding: t -*-

;; Author: Julian Hoch
;; Maintainer: Julian Hoch
;; Version: 0.1.0
;; Package-Requires: (plz)
;; Homepage: https://github.com/julian-hoch/infisical.el
;; Keywords: secrets


;; This file is not part of GNU Emacs

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


;;; Commentary:

;; This package provides functions to interact with the Infisical secret
;; manager.  It implements simple API token authentication and functions to
;; retrieve secret names and values.

;;; Customization

(defgroup infisical ()
  "Integration with Infisical secret manager."
  :group 'tools)

(defcustom infisical-host "infisical.local"
  "The Infisical host."
  :type 'string
  :group 'infisical)

(defcustom infisical-workspace "default-workspace"
  "The Infisical workspace slug."
  :type 'string
  :group 'infisical)

(defcustom infisical-environment "prod"
  "The Infisical environment."
  :type 'string
  :group 'infisical)

(defcustom infisical-api-token nil
  "The Infisical API token."
  :type 'string
  :group 'infisical)

;;; Code:

(defun infisical-get-secret-names (&optional host workspace environment)
  "Retrieve the list of secret names from Infisical."
  (unless infisical-api-token
    (error "Infisical API token is not set. Please set `infisical-api-token` variable."))
  (let* ((url (infisical--get-secret-list-url host workspace environment))
         (auth (format "Bearer %s" infisical-api-token))
         (response (plz 'get url
                     :headers `(("Authorization" . ,auth))))
         (payload (json-parse-string response))
         (secrets (gethash "secrets" payload)))
    (mapcar  
     (lambda (secret) (gethash "secretKey" secret))
     secrets)))

(defun infisical-get-secret-value (key &optional host workspace environment)
  "Retrieve the secret value for KEY from Infisical."
  (unless infisical-api-token
    (error "Infisical API token is not set. Please set `infisical-api-token` variable."))
  (let* ((url (infisical--get-secret-value-url key host workspace environment))
         (auth (format "Bearer %s" infisical-api-token))
         (response (plz 'get url
                     :headers `(("Authorization" . ,auth))))
         (payload (json-parse-string response))
         (secret (gethash "secret" payload)))
    (gethash "secretValue" secret))) 

(defun infisical--get-secret-list-url (&optional host workspace environment)
  "Construct the Infisical API URL for fetching secrets."
  (let ((host (or host infisical-host))
        (workspace (or workspace infisical-workspace))
        (environment (or environment infisical-environment)))
    (format "https://%s/api/v3/secrets/raw?workspaceSlug=%s&environment=%s&viewSecretValue=false"
            host workspace environment)))

(defun infisical--get-secret-value-url (key &optional host workspace environment)
  "Construct the Infisical API URL for fetching secrets."
  (let ((host (or host infisical-host))
        (workspace (or workspace infisical-workspace))
        (environment (or environment infisical-environment)))
    (format "https://%s/api/v3/secrets/raw/%s?workspaceSlug=%s&environment=%s&viewSecretValue=true"
            host key workspace environment)))

(provide 'infisical)

;;; infisical.el ends here
