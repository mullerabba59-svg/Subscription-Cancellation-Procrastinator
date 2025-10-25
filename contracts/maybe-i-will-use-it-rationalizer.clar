;; Maybe I Will Use It Rationalizer
;; Generates excuses for keeping Premium Meditation App Tier 3 and similar services

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))

;; Commitment level constants
(define-constant commitment-none u0)
(define-constant commitment-low u1)
(define-constant commitment-medium u2)
(define-constant commitment-high u3)
(define-constant commitment-delusional u4)

;; Rationalization category constants
(define-constant category-financial u1)
(define-constant category-personal-growth u2)
(define-constant category-productivity u3)
(define-constant category-entertainment u4)
(define-constant category-health u5)

;; Data Variables
(define-data-var rationalization-counter uint u0)
(define-data-var total-intentions uint u0)

;; Data Maps
(define-map rationalizations
  { rationalization-id: uint }
  {
    user: principal,
    service-name: (string-ascii 100),
    excuse-text: (string-ascii 500),
    category: uint,
    commitment-level: uint,
    times-used: uint,
    actually-used: bool,
    created-at: uint,
    last-updated: uint
  }
)

(define-map user-rationalization-list
  { user: principal }
  { rationalization-ids: (list 100 uint) }
)

(define-map usage-intentions
  { intention-id: uint }
  {
    rationalization-id: uint,
    user: principal,
    intended-date: uint,
    fulfilled: bool,
    excuse-for-not-using: (string-ascii 300),
    created-at: uint
  }
)

(define-map service-statistics
  { service-name: (string-ascii 100) }
  {
    total-rationalizations: uint,
    total-users: uint,
    average-commitment: uint,
    actually-used-count: uint
  }
)

(define-map user-profiles
  { user: principal }
  {
    total-rationalizations: uint,
    total-intentions: uint,
    fulfilled-intentions: uint,
    average-commitment: uint,
    most-used-category: uint
  }
)

;; Private Functions
(define-private (add-rationalization-to-user (user principal) (rationalization-id uint))
  (let (
    (current-list (default-to { rationalization-ids: (list) } 
                   (map-get? user-rationalization-list { user: user })))
    (updated-list (unwrap-panic (as-max-len? 
                   (append (get rationalization-ids current-list) rationalization-id) u100)))
  )
    (map-set user-rationalization-list { user: user } { rationalization-ids: updated-list })
    true
  )
)

(define-private (update-user-profile (user principal) (category uint) (commitment uint))
  (let (
    (profile (default-to 
      { 
        total-rationalizations: u0,
        total-intentions: u0,
        fulfilled-intentions: u0,
        average-commitment: u0,
        most-used-category: category
      }
      (map-get? user-profiles { user: user })))
  )
    (map-set user-profiles
      { user: user }
      (merge profile {
        total-rationalizations: (+ (get total-rationalizations profile) u1),
        average-commitment: (/ (+ (* (get average-commitment profile) 
                                    (get total-rationalizations profile))
                                  commitment)
                              (+ (get total-rationalizations profile) u1))
      })
    )
    true
  )
)

;; Public Functions
(define-public (add-rationalization
  (service-name (string-ascii 100))
  (excuse-text (string-ascii 500))
  (category uint)
  (commitment-level uint))
  (let (
    (rationalization-id (+ (var-get rationalization-counter) u1))
  )
    (asserts! (<= commitment-level commitment-delusional) err-invalid-input)
    (asserts! (and (>= category category-financial) 
                   (<= category category-health)) err-invalid-input)
    
    (map-set rationalizations
      { rationalization-id: rationalization-id }
      {
        user: tx-sender,
        service-name: service-name,
        excuse-text: excuse-text,
        category: category,
        commitment-level: commitment-level,
        times-used: u0,
        actually-used: false,
        created-at: burn-block-height,
        last-updated: burn-block-height
      }
    )
    
    (add-rationalization-to-user tx-sender rationalization-id)
    (update-user-profile tx-sender category commitment-level)
    (var-set rationalization-counter rationalization-id)
    (ok rationalization-id)
  )
)

(define-public (record-usage-intention
  (rationalization-id uint)
  (intended-date uint))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
    (intention-id (+ (var-get total-intentions) u1))
  )
    (asserts! (is-eq (get user rationalization) tx-sender) err-unauthorized)
    
    (map-set usage-intentions
      { intention-id: intention-id }
      {
        rationalization-id: rationalization-id,
        user: tx-sender,
        intended-date: intended-date,
        fulfilled: false,
        excuse-for-not-using: "",
        created-at: burn-block-height
      }
    )
    
    (var-set total-intentions intention-id)
    (ok intention-id)
  )
)

(define-public (mark-rationalization-used (rationalization-id uint) (actually-used bool))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
  )
    (asserts! (is-eq (get user rationalization) tx-sender) err-unauthorized)
    
    (map-set rationalizations
      { rationalization-id: rationalization-id }
      (merge rationalization {
        times-used: (+ (get times-used rationalization) u1),
        actually-used: actually-used,
        last-updated: burn-block-height
      })
    )
    (ok true)
  )
)

(define-public (update-commitment-level (rationalization-id uint) (new-commitment uint))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
  )
    (asserts! (is-eq (get user rationalization) tx-sender) err-unauthorized)
    (asserts! (<= new-commitment commitment-delusional) err-invalid-input)
    
    (map-set rationalizations
      { rationalization-id: rationalization-id }
      (merge rationalization {
        commitment-level: new-commitment,
        last-updated: burn-block-height
      })
    )
    (ok true)
  )
)

(define-public (fulfill-intention (intention-id uint) (fulfilled bool) (excuse (string-ascii 300)))
  (let (
    (intention (unwrap! (map-get? usage-intentions { intention-id: intention-id }) err-not-found))
  )
    (asserts! (is-eq (get user intention) tx-sender) err-unauthorized)
    
    (map-set usage-intentions
      { intention-id: intention-id }
      (merge intention {
        fulfilled: fulfilled,
        excuse-for-not-using: excuse
      })
    )
    (ok true)
  )
)

(define-public (update-service-stats (service-name (string-ascii 100)))
  (let (
    (stats (default-to
      {
        total-rationalizations: u0,
        total-users: u0,
        average-commitment: u0,
        actually-used-count: u0
      }
      (map-get? service-statistics { service-name: service-name })))
  )
    (map-set service-statistics
      { service-name: service-name }
      (merge stats {
        total-rationalizations: (+ (get total-rationalizations stats) u1)
      })
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-rationalization (rationalization-id uint))
  (ok (map-get? rationalizations { rationalization-id: rationalization-id }))
)

(define-read-only (get-user-rationalizations (user principal))
  (ok (map-get? user-rationalization-list { user: user }))
)

(define-read-only (get-usage-intention (intention-id uint))
  (ok (map-get? usage-intentions { intention-id: intention-id }))
)

(define-read-only (get-service-stats (service-name (string-ascii 100)))
  (ok (map-get? service-statistics { service-name: service-name }))
)

(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles { user: user }))
)

(define-read-only (check-commitment-level (rationalization-id uint))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
  )
    (ok (get commitment-level rationalization))
  )
)

(define-read-only (get-total-rationalizations)
  (ok (var-get rationalization-counter))
)

(define-read-only (get-total-intentions)
  (ok (var-get total-intentions))
)

(define-read-only (is-rationalization-used (rationalization-id uint))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
  )
    (ok (get actually-used rationalization))
  )
)

(define-read-only (get-rationalization-category (rationalization-id uint))
  (let (
    (rationalization (unwrap! (map-get? rationalizations { rationalization-id: rationalization-id }) 
                     err-not-found))
  )
    (ok (get category rationalization))
  )
)

(define-read-only (calculate-self-delusion-score (user principal))
  (let (
    (profile (unwrap! (map-get? user-profiles { user: user }) err-not-found))
    (fulfillment-rate (if (> (get total-intentions profile) u0)
                         (/ (* (get fulfilled-intentions profile) u100) 
                            (get total-intentions profile))
                         u0))
  )
    (ok (- u100 fulfillment-rate))
  )
)

