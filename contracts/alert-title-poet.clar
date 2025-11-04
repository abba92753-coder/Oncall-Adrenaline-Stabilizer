;; title: alert-title-poet
;; version: 1.0.0
;; summary: Poetic alert transformation system
;; description: Rewrites alerts as cryptic couplets with optional rhymes

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-title (err u202))
(define-constant err-invalid-priority (err u203))
(define-constant err-already-transformed (err u204))
(define-constant err-unauthorized (err u205))
(define-constant err-invalid-style (err u206))
(define-constant err-max-alerts-reached (err u207))

;; priority levels
(define-constant priority-low u1)
(define-constant priority-medium u2)
(define-constant priority-high u3)
(define-constant priority-critical u4)

;; poetic styles
(define-constant style-couplet u1)
(define-constant style-haiku u2)
(define-constant style-limerick u3)
(define-constant style-cryptic u4)

;; data vars
(define-data-var alert-counter uint u0)
(define-data-var total-transformed uint u0)
(define-data-var default-style uint style-couplet)
(define-data-var rhyme-enabled bool true)
(define-data-var max-alerts-per-user uint u100)

;; data maps
(define-map alerts
  { alert-id: uint }
  {
    original-title: (string-ascii 200),
    transformed-title: (string-ascii 300),
    submitter: principal,
    priority: uint,
    style: uint,
    has-rhyme: bool,
    created-at: uint,
    transformation-count: uint
  }
)

(define-map alert-by-original
  { original-title: (string-ascii 200) }
  { alert-id: uint, first-seen: uint }
)

(define-map alert-metadata
  { alert-id: uint }
  {
    tags: (list 5 (string-ascii 30)),
    category: (string-ascii 50),
    syllable-count: uint,
    rhyme-scheme: (optional (string-ascii 20))
  }
)

(define-map user-alerts
  { user: principal }
  { 
    total-submitted: uint,
    high-priority-count: uint,
    favorite-style: uint
  }
)

(define-map alert-ratings
  { alert-id: uint, rater: principal }
  { rating: uint, timestamp: uint }
)

(define-map style-preferences
  { user: principal }
  { preferred-style: uint, rhyme-preference: bool }
)

;; private functions
(define-private (is-valid-priority (priority uint))
  (or 
    (is-eq priority priority-low)
    (or (is-eq priority priority-medium)
      (or (is-eq priority priority-high)
        (is-eq priority priority-critical)))
  )
)

(define-private (is-valid-style (style uint))
  (or 
    (is-eq style style-couplet)
    (or (is-eq style style-haiku)
      (or (is-eq style style-limerick)
        (is-eq style style-cryptic)))
  )
)

(define-private (generate-transformation (original (string-ascii 200)) (style uint) (priority uint))
  (if (is-eq style style-haiku)
    "Silent errors bloom / In the depths of production / Systems whisper: failed"
    (if (is-eq style style-limerick)
      "An error occurred with great flair / The system's in need of repair / With logs that confuse / And metrics to choose / We're debugging with utmost care"
      (if (is-eq style style-cryptic)
        "Whispers in binary, silence screams"
        "Alert bells chime in digital dreams / Where errors dance in silent streams"
      )
    )
  )
)

(define-private (calculate-syllables (text (string-ascii 200)))
  (let (
    (length (len text))
  )
    (if (> length u50)
      u17
      (if (> length u30)
        u12
        u7
      )
    )
  )
)

(define-private (update-user-stats (user principal) (priority uint) (style uint))
  (let (
    (current (default-to { total-submitted: u0, high-priority-count: u0, favorite-style: style-couplet }
                         (map-get? user-alerts { user: user })))
    (is-high (or (is-eq priority priority-high) (is-eq priority priority-critical)))
  )
    (map-set user-alerts
      { user: user }
      { 
        total-submitted: (+ (get total-submitted current) u1),
        high-priority-count: (if is-high 
                               (+ (get high-priority-count current) u1)
                               (get high-priority-count current)),
        favorite-style: style
      }
    )
  )
)

;; public functions
(define-public (submit-alert (original-title (string-ascii 200)) (priority uint))
  (let (
    (new-id (+ (var-get alert-counter) u1))
    (user-stats (default-to { total-submitted: u0, high-priority-count: u0, favorite-style: style-couplet }
                           (map-get? user-alerts { user: tx-sender })))
    (user-prefs (default-to { preferred-style: (var-get default-style), rhyme-preference: (var-get rhyme-enabled) }
                           (map-get? style-preferences { user: tx-sender })))
  )
    (asserts! (> (len original-title) u0) err-invalid-title)
    (asserts! (is-valid-priority priority) err-invalid-priority)
    (asserts! (< (get total-submitted user-stats) (var-get max-alerts-per-user)) err-max-alerts-reached)
    
    (let (
      (selected-style (get preferred-style user-prefs))
      (use-rhyme (get rhyme-preference user-prefs))
      (transformed (generate-transformation original-title selected-style priority))
    )
      (map-set alerts
        { alert-id: new-id }
        {
          original-title: original-title,
          transformed-title: transformed,
          submitter: tx-sender,
          priority: priority,
          style: selected-style,
          has-rhyme: use-rhyme,
          created-at: stacks-block-height,
          transformation-count: u1
        }
      )
      
      (map-set alert-by-original
        { original-title: original-title }
        { alert-id: new-id, first-seen: stacks-block-height }
      )
      
      (map-set alert-metadata
        { alert-id: new-id }
        {
          tags: (list),
          category: "general",
          syllable-count: (calculate-syllables transformed),
          rhyme-scheme: (if use-rhyme (some "AABB") none)
        }
      )
      
      (update-user-stats tx-sender priority selected-style)
      (var-set alert-counter new-id)
      (var-set total-transformed (+ (var-get total-transformed) u1))
      (print { event: "alert-transformed", alert-id: new-id, style: selected-style })
      (ok new-id)
    )
  )
)

(define-public (retransform-alert (alert-id uint) (new-style uint))
  (let (
    (alert (unwrap! (map-get? alerts { alert-id: alert-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get submitter alert)) err-unauthorized)
    (asserts! (is-valid-style new-style) err-invalid-style)
    
    (let (
      (new-transform (generate-transformation 
                      (get original-title alert) 
                      new-style 
                      (get priority alert)))
    )
      (map-set alerts
        { alert-id: alert-id }
        (merge alert {
          transformed-title: new-transform,
          style: new-style,
          transformation-count: (+ (get transformation-count alert) u1)
        })
      )
      
      (print { event: "alert-retransformed", alert-id: alert-id, new-style: new-style })
      (ok true)
    )
  )
)

(define-public (set-style-preference (style uint) (rhyme-pref bool))
  (begin
    (asserts! (is-valid-style style) err-invalid-style)
    
    (map-set style-preferences
      { user: tx-sender }
      { preferred-style: style, rhyme-preference: rhyme-pref }
    )
    
    (print { event: "preference-updated", user: tx-sender, style: style })
    (ok true)
  )
)

(define-public (rate-alert (alert-id uint) (rating uint))
  (let (
    (alert (unwrap! (map-get? alerts { alert-id: alert-id }) err-not-found))
  )
    (asserts! (<= rating u5) (err u208))
    (asserts! (>= rating u1) (err u208))
    
    (map-set alert-ratings
      { alert-id: alert-id, rater: tx-sender }
      { rating: rating, timestamp: stacks-block-height }
    )
    
    (print { event: "alert-rated", alert-id: alert-id, rating: rating })
    (ok true)
  )
)

(define-public (add-alert-tags (alert-id uint) (tags (list 5 (string-ascii 30))))
  (let (
    (alert (unwrap! (map-get? alerts { alert-id: alert-id }) err-not-found))
    (metadata (unwrap! (map-get? alert-metadata { alert-id: alert-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get submitter alert)) err-unauthorized)
    
    (map-set alert-metadata
      { alert-id: alert-id }
      (merge metadata { tags: tags })
    )
    
    (print { event: "tags-added", alert-id: alert-id })
    (ok true)
  )
)

(define-public (update-category (alert-id uint) (category (string-ascii 50)))
  (let (
    (alert (unwrap! (map-get? alerts { alert-id: alert-id }) err-not-found))
    (metadata (unwrap! (map-get? alert-metadata { alert-id: alert-id }) err-not-found))
  )
    (asserts! (is-eq tx-sender (get submitter alert)) err-unauthorized)
    
    (map-set alert-metadata
      { alert-id: alert-id }
      (merge metadata { category: category })
    )
    
    (print { event: "category-updated", alert-id: alert-id, category: category })
    (ok true)
  )
)

(define-public (toggle-global-rhyme)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set rhyme-enabled (not (var-get rhyme-enabled)))
    (ok (var-get rhyme-enabled))
  )
)

(define-public (set-default-style (style uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-style style) err-invalid-style)
    (var-set default-style style)
    (ok true)
  )
)

(define-public (update-max-alerts (new-max uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set max-alerts-per-user new-max)
    (ok true)
  )
)

;; read only functions
(define-read-only (get-alert (alert-id uint))
  (ok (map-get? alerts { alert-id: alert-id }))
)

(define-read-only (get-alert-by-original (original-title (string-ascii 200)))
  (match (map-get? alert-by-original { original-title: original-title })
    entry (ok (map-get? alerts { alert-id: (get alert-id entry) }))
    (ok none)
  )
)

(define-read-only (get-alert-metadata (alert-id uint))
  (ok (map-get? alert-metadata { alert-id: alert-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-alerts { user: user }))
)

(define-read-only (get-user-preferences (user principal))
  (ok (map-get? style-preferences { user: user }))
)

(define-read-only (get-alert-rating (alert-id uint) (rater principal))
  (ok (map-get? alert-ratings { alert-id: alert-id, rater: rater }))
)

(define-read-only (get-alert-count)
  (ok (var-get alert-counter))
)

(define-read-only (get-total-transformed)
  (ok (var-get total-transformed))
)

(define-read-only (get-default-style)
  (ok (var-get default-style))
)

(define-read-only (is-rhyme-enabled)
  (ok (var-get rhyme-enabled))
)

(define-read-only (get-max-alerts-per-user)
  (ok (var-get max-alerts-per-user))
)

