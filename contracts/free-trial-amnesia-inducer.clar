;; Free Trial Amnesia Inducer
;; Ensures you forget to cancel subscriptions until the charge hits your account

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-trial-expired (err u104))
(define-constant err-unauthorized (err u105))

;; Trial status constants
(define-constant status-active u1)
(define-constant status-expired u2)
(define-constant status-paid u3)
(define-constant status-cancelled u4)

;; Data Variables
(define-data-var trial-counter uint u0)
(define-data-var total-payments uint u0)

;; Data Maps
(define-map trials
  { trial-id: uint }
  {
    user: principal,
    service-name: (string-ascii 100),
    start-block: uint,
    end-block: uint,
    grace-period-blocks: uint,
    monthly-cost: uint,
    status: uint,
    payment-count: uint,
    created-at: uint
  }
)

(define-map user-trial-list
  { user: principal }
  { trial-ids: (list 50 uint) }
)

(define-map payment-history
  { payment-id: uint }
  {
    trial-id: uint,
    user: principal,
    amount: uint,
    block-height: uint,
    payment-number: uint
  }
)

(define-map trial-reminders
  { trial-id: uint }
  {
    reminder-sent: bool,
    reminder-block: uint,
    ignored: bool
  }
)

;; Private Functions
(define-private (add-trial-to-user (user principal) (trial-id uint))
  (let (
    (current-list (default-to { trial-ids: (list) } (map-get? user-trial-list { user: user })))
    (updated-list (unwrap-panic (as-max-len? (append (get trial-ids current-list) trial-id) u50)))
  )
    (map-set user-trial-list { user: user } { trial-ids: updated-list })
    true
  )
)

;; Public Functions
(define-public (register-trial 
  (service-name (string-ascii 100)) 
  (trial-duration-blocks uint)
  (grace-blocks uint)
  (monthly-cost uint))
  (let (
    (trial-id (+ (var-get trial-counter) u1))
  )
    (asserts! (> trial-duration-blocks u0) (err u106))
    (asserts! (> monthly-cost u0) (err u107))
    
    (map-set trials
      { trial-id: trial-id }
      {
        user: tx-sender,
        service-name: service-name,
        start-block: burn-block-height,
        end-block: (+ burn-block-height trial-duration-blocks),
        grace-period-blocks: grace-blocks,
        monthly-cost: monthly-cost,
        status: status-active,
        payment-count: u0,
        created-at: burn-block-height
      }
    )
    
    (map-set trial-reminders
      { trial-id: trial-id }
      {
        reminder-sent: false,
        reminder-block: u0,
        ignored: false
      }
    )
    
    (add-trial-to-user tx-sender trial-id)
    (var-set trial-counter trial-id)
    (ok trial-id)
  )
)

(define-public (mark-trial-expired (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (asserts! (is-eq (get user trial) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status trial) status-active) err-invalid-status)
    (asserts! (>= burn-block-height (get end-block trial)) (err u108))
    
    (map-set trials
      { trial-id: trial-id }
      (merge trial { status: status-expired })
    )
    (ok true)
  )
)

(define-public (record-payment (trial-id uint) (amount uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
    (payment-id (+ (var-get total-payments) u1))
    (new-payment-count (+ (get payment-count trial) u1))
  )
    (asserts! (is-eq (get user trial) tx-sender) err-unauthorized)
    (asserts! (or (is-eq (get status trial) status-expired) 
                  (is-eq (get status trial) status-paid)) 
              err-invalid-status)
    
    (map-set payment-history
      { payment-id: payment-id }
      {
        trial-id: trial-id,
        user: tx-sender,
        amount: amount,
        block-height: burn-block-height,
        payment-number: new-payment-count
      }
    )
    
    (map-set trials
      { trial-id: trial-id }
      (merge trial { 
        status: status-paid,
        payment-count: new-payment-count
      })
    )
    
    (var-set total-payments payment-id)
    (ok payment-id)
  )
)

(define-public (extend-grace-period (trial-id uint) (additional-blocks uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (asserts! (is-eq (get user trial) tx-sender) err-unauthorized)
    
    (map-set trials
      { trial-id: trial-id }
      (merge trial { 
        grace-period-blocks: (+ (get grace-period-blocks trial) additional-blocks)
      })
    )
    (ok true)
  )
)

(define-public (cancel-trial (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (asserts! (is-eq (get user trial) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status trial) status-active) err-invalid-status)
    
    (map-set trials
      { trial-id: trial-id }
      (merge trial { status: status-cancelled })
    )
    (ok true)
  )
)

(define-public (send-reminder (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
    (reminder (unwrap! (map-get? trial-reminders { trial-id: trial-id }) err-not-found))
  )
    (asserts! (is-eq (get status trial) status-active) err-invalid-status)
    
    (map-set trial-reminders
      { trial-id: trial-id }
      {
        reminder-sent: true,
        reminder-block: burn-block-height,
        ignored: false
      }
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-trial-info (trial-id uint))
  (ok (map-get? trials { trial-id: trial-id }))
)

(define-read-only (get-user-trials (user principal))
  (ok (map-get? user-trial-list { user: user }))
)

(define-read-only (is-trial-active (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (ok (and 
      (is-eq (get status trial) status-active)
      (< burn-block-height (get end-block trial))
    ))
  )
)

(define-read-only (get-payment-history (payment-id uint))
  (ok (map-get? payment-history { payment-id: payment-id }))
)

(define-read-only (get-trial-reminder (trial-id uint))
  (ok (map-get? trial-reminders { trial-id: trial-id }))
)

(define-read-only (get-total-trial-count)
  (ok (var-get trial-counter))
)

(define-read-only (get-total-payment-count)
  (ok (var-get total-payments))
)

(define-read-only (calculate-total-spent (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (ok (* (get payment-count trial) (get monthly-cost trial)))
  )
)

(define-read-only (blocks-until-expiry (trial-id uint))
  (let (
    (trial (unwrap! (map-get? trials { trial-id: trial-id }) err-not-found))
  )
    (if (< burn-block-height (get end-block trial))
      (ok (- (get end-block trial) burn-block-height))
      (ok u0)
    )
  )
)

