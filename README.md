- [Installation](#org005ff64)
  - [Setup](#org8d435fc)
  - [Usage](#org58c1eb9)
  - [Limitations](#org5874a75)


# Table of Contents

1.  [Installation](#org005ff64)
2.  [Setup](#org8d435fc)
3.  [Usage](#org58c1eb9)
4.  [Limitations](#org5874a75)

This package provides integration with the Infisical secrets management platform. It allows users to retrieve secrets stored in Infisical directly from Emacs.


<a id="org005ff64"></a>

# Installation

The simplest way to get started is with `use-package`. If you use `straight` like me, add the following to your Emacs configuration (for other package managers, I'm sure you will know how to adapt this):

```emacs-lisp
(use-package infisical
  :straight (:host github :repo "julian-hoch/infisical.el")
  :custom
  (infisical-api-token (password-store-get "API-Keys/Infisical/token"))
  (infisical-host "infisical.my-domain.com") ;; adjust to your infisical host
  (infisical-environment "prod") ;; adjust to your environment
  (infisical-workspace "my-workspace-slug")) ;; adjust to your workspace slug
```

Note that I am using `password-store-get` from `pass` to retrieve my Infisical API token. You can, of course, use any method you like to store and retrieve the token securely.


<a id="org8d435fc"></a>

# Setup

Set up a machine identity (level "member") for Emacs in Infisical (via the Infisical access control panel). Add an authentication of type "Token Auth," generate a token, and copy it (this token needs to be stored locally where Emacs runs, e.g., using `pass` or `auth-source`). Then, in your project, add the machine identity to the project with role "viewer."


<a id="org58c1eb9"></a>

# Usage

For now, the only really useful function is `infisical-get-secret-value`, which retrieves the value of a secret by its key. You can use this wherever you need to access secrets in your Emacs workflows, e.g. in configuration files, scripts, etc.

```emacs-lisp
(infisical-get-secret-value "my-secret")
```


<a id="org5874a75"></a>

# Limitations

Currently, this package only supports retrieving secrets. Future versions may include additional functionality such as storing. The only authentication method supported is via token. Tokens need to be managed manually for now. It is assumed that the Infisical instance is hosted via HTTPS.
