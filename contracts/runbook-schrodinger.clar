;; title: runbook-schrodinger
;; version: 1.0.0
;; summary: Quantum runbook management system
;; description: Ensures runbooks exist but only in archived Confluence spaces

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-version (err u105))
(define-constant err-archived (err u106))
(define-constant err-not-archived (err u107))
(define-constant err-invalid-title (err u108))

;; status constants
(define-constant status-active u1)
(define-constant status-archived u2)
(define-constant status-deprecated u3)
(define-constant status-quantum u4)

;; data vars
(define-data-var runbook-counter uint u0)
(define-data-var total-archived uint u0)
(define-data-var maintenance-mode bool false)

;; data maps
(define-map runbooks
  { runbook-id: uint }
  {
    title: (string-ascii 100),
    version: (string-ascii 20),
    creator: principal,
    status: uint,
    created-at: uint,
    updated-at: uint,
    archive-location: (optional (string-ascii 200)),
    observation-count: uint,
    is-quantum: bool
  }
)

(define-map runbook-by-title
  { title: (string-ascii 100) }
  { runbook-id: uint }
)

(define-map runbook-metadata
  { runbook-id: uint }
  {
    description: (string-ascii 500),
    tags: (list 10 (string-ascii 30)),
    confluence-url: (optional (string-ascii 200)),
    last-observer: (optional principal)
  }
)

(define-map runbook-access
  { runbook-id: uint, user: principal }
  { can-view: bool, can-edit: bool, can-archive: bool }
)

(define-map user-runbook-count
  { user: principal }
  { count: uint, archived-count: uint }
)

;; private functions
(define-private (is-valid-status (status uint))
  (or 
    (is-eq status status-active)
    (or (is-eq status status-archived)
      (or (is-eq status status-deprecated)
        (is-eq status status-quantum)))
  )
)

(define-private (collapse-wave-function (runbook-id uint))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) false))
  )
    (if (get is-quantum runbook)
      (begin
        (map-set runbooks
          { runbook-id: runbook-id }
          (merge runbook {
            observation-count: (+ (get observation-count runbook) u1),
            updated-at: stacks-block-height
          })
        )
        true
      )
      true
    )
  )
)

(define-private (update-user-count (user principal) (is-archive bool))
  (let (
    (current (default-to { count: u0, archived-count: u0 } 
                         (map-get? user-runbook-count { user: user })))
  )
    (if is-archive
      (map-set user-runbook-count
        { user: user }
        { 
          count: (get count current),
          archived-count: (+ (get archived-count current) u1)
        }
      )
      (map-set user-runbook-count
        { user: user }
        { 
          count: (+ (get count current) u1),
          archived-count: (get archived-count current)
        }
      )
    )
  )
)

;; public functions
(define-public (register-runbook (title (string-ascii 100)) (version (string-ascii 20)) (description (string-ascii 500)))
  (let (
    (new-id (+ (var-get runbook-counter) u1))
  )
    (asserts! (> (len title) u0) err-invalid-title)
    (asserts! (> (len version) u0) err-invalid-version)
    (asserts! (is-none (map-get? runbook-by-title { title: title })) err-already-exists)
    (asserts! (not (var-get maintenance-mode)) err-unauthorized)
    
    (map-set runbooks
      { runbook-id: new-id }
      {
        title: title,
        version: version,
        creator: tx-sender,
        status: status-active,
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        archive-location: none,
        observation-count: u0,
        is-quantum: true
      }
    )
    
    (map-set runbook-by-title { title: title } { runbook-id: new-id })
    
    (map-set runbook-metadata
      { runbook-id: new-id }
      {
        description: description,
        tags: (list),
        confluence-url: none,
        last-observer: none
      }
    )
    
    (map-set runbook-access
      { runbook-id: new-id, user: tx-sender }
      { can-view: true, can-edit: true, can-archive: true }
    )
    
    (update-user-count tx-sender false)
    (var-set runbook-counter new-id)
    (print { event: "runbook-registered", runbook-id: new-id, title: title })
    (ok new-id)
  )
)

(define-public (archive-runbook (runbook-id uint) (location (string-ascii 200)))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) err-not-found))
    (access (default-to { can-view: false, can-edit: false, can-archive: false }
                        (map-get? runbook-access { runbook-id: runbook-id, user: tx-sender })))
  )
    (asserts! (or (is-eq tx-sender (get creator runbook)) 
                  (get can-archive access)) err-unauthorized)
    (asserts! (not (is-eq (get status runbook) status-archived)) err-archived)
    
    (map-set runbooks
      { runbook-id: runbook-id }
      (merge runbook {
        status: status-archived,
        archive-location: (some location),
        updated-at: stacks-block-height
      })
    )
    
    (var-set total-archived (+ (var-get total-archived) u1))
    (update-user-count (get creator runbook) true)
    (print { event: "runbook-archived", runbook-id: runbook-id, location: location })
    (ok true)
  )
)

(define-public (update-runbook-version (runbook-id uint) (new-version (string-ascii 20)))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) err-not-found))
    (access (default-to { can-view: false, can-edit: false, can-archive: false }
                        (map-get? runbook-access { runbook-id: runbook-id, user: tx-sender })))
  )
    (asserts! (or (is-eq tx-sender (get creator runbook)) 
                  (get can-edit access)) err-unauthorized)
    (asserts! (is-eq (get status runbook) status-active) err-invalid-status)
    (asserts! (> (len new-version) u0) err-invalid-version)
    
    (map-set runbooks
      { runbook-id: runbook-id }
      (merge runbook {
        version: new-version,
        updated-at: stacks-block-height
      })
    )
    
    (print { event: "version-updated", runbook-id: runbook-id, version: new-version })
    (ok true)
  )
)

(define-public (observe-runbook (runbook-id uint))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) err-not-found))
    (metadata (unwrap! (map-get? runbook-metadata { runbook-id: runbook-id }) err-not-found))
  )
    (collapse-wave-function runbook-id)
    
    (map-set runbook-metadata
      { runbook-id: runbook-id }
      (merge metadata { last-observer: (some tx-sender) })
    )
    
    (print { event: "runbook-observed", runbook-id: runbook-id, observer: tx-sender })
    (ok (get observation-count runbook))
  )
)

(define-public (grant-access (runbook-id uint) (user principal) (can-edit bool) (can-archive bool))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get creator runbook)) err-unauthorized)
    
    (map-set runbook-access
      { runbook-id: runbook-id, user: user }
      { can-view: true, can-edit: can-edit, can-archive: can-archive }
    )
    
    (print { event: "access-granted", runbook-id: runbook-id, user: user })
    (ok true)
  )
)

(define-public (update-confluence-url (runbook-id uint) (url (string-ascii 200)))
  (let (
    (runbook (unwrap! (map-get? runbooks { runbook-id: runbook-id }) err-not-found))
    (metadata (unwrap! (map-get? runbook-metadata { runbook-id: runbook-id }) err-not-found))
    (access (default-to { can-view: false, can-edit: false, can-archive: false }
                        (map-get? runbook-access { runbook-id: runbook-id, user: tx-sender })))
  )
    (asserts! (or (is-eq tx-sender (get creator runbook)) 
                  (get can-edit access)) err-unauthorized)
    
    (map-set runbook-metadata
      { runbook-id: runbook-id }
      (merge metadata { confluence-url: (some url) })
    )
    
    (print { event: "confluence-url-updated", runbook-id: runbook-id })
    (ok true)
  )
)

(define-public (toggle-maintenance-mode)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set maintenance-mode (not (var-get maintenance-mode)))
    (ok (var-get maintenance-mode))
  )
)

;; read only functions
(define-read-only (get-runbook (runbook-id uint))
  (ok (map-get? runbooks { runbook-id: runbook-id }))
)

(define-read-only (get-runbook-by-title (title (string-ascii 100)))
  (match (map-get? runbook-by-title { title: title })
    entry (ok (map-get? runbooks { runbook-id: (get runbook-id entry) }))
    (ok none)
  )
)

(define-read-only (get-runbook-metadata (runbook-id uint))
  (ok (map-get? runbook-metadata { runbook-id: runbook-id }))
)

(define-read-only (get-user-access (runbook-id uint) (user principal))
  (ok (map-get? runbook-access { runbook-id: runbook-id, user: user }))
)

(define-read-only (get-runbook-count)
  (ok (var-get runbook-counter))
)

(define-read-only (get-archived-count)
  (ok (var-get total-archived))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-runbook-count { user: user }))
)

(define-read-only (is-runbook-archived (runbook-id uint))
  (match (map-get? runbooks { runbook-id: runbook-id })
    runbook (ok (is-eq (get status runbook) status-archived))
    err-not-found
  )
)

(define-read-only (get-maintenance-status)
  (ok (var-get maintenance-mode))
)

