(define-constant err-owner-only (err u100))
(define-constant err-invalid-split (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-percentage (err u104))
(define-constant err-insufficient-amount (err u105))
(define-constant err-transfer-failed (err u106))
(define-constant err-invalid-recipient (err u107))

(define-map splits
  { split-id: uint }
  {
    creator: principal,
    name: (string-ascii 50),
    active: bool
  }
)

(define-map split-recipients
  { split-id: uint, recipient: principal }
  { percentage: uint }
)

(define-map recipient-list
  { split-id: uint, index: uint }
  { recipient: principal }
)

(define-map recipient-count
  { split-id: uint }
  { count: uint }
)

(define-data-var next-split-id uint u1)

;; Temporary storage for iteration context
(define-data-var current-recipients (list 10 principal) (list))
(define-data-var current-percentages (list 10 uint) (list))
(define-data-var current-total-amount uint u0)

(define-constant LIST-10 (list u0 u1 u2 u3 u4 u5 u6 u7 u8 u9))

(define-private (sum-percentages (percentage uint) (total uint))
  (+ total percentage)
)

(define-read-only (get-split (split-id uint))
  (map-get? splits { split-id: split-id })
)

(define-read-only (get-recipient-percentage (split-id uint) (recipient principal))
  (map-get? split-recipients { split-id: split-id, recipient: recipient })
)

(define-read-only (get-recipient-at-index (split-id uint) (index uint))
  (map-get? recipient-list { split-id: split-id, index: index })
)

(define-read-only (get-recipient-count (split-id uint))
  (default-to { count: u0 } (map-get? recipient-count { split-id: split-id }))
)

(define-read-only (get-next-split-id)
  (var-get next-split-id)
)

(define-private (add-recipient-to-list (split-id uint) (recipient principal) (current-count uint))
  (begin
    (map-set recipient-list
      { split-id: split-id, index: current-count }
      { recipient: recipient }
    )
    (map-set recipient-count
      { split-id: split-id }
      { count: (+ current-count u1) }
    )
    true
  )
)

(define-private (process-recipient-step (index uint) (result (response uint uint)))
  (match result
    split-id
    (let
      (
        (recipients (var-get current-recipients))
        (percentages (var-get current-percentages))
      )
      (if (< index (len recipients))
        (let
          (
            (recipient (unwrap-panic (element-at recipients index)))
            (percentage (unwrap-panic (element-at percentages index)))
            (current-count (get count (get-recipient-count split-id)))
          )
          (begin
            (asserts! (> percentage u0) err-invalid-percentage)
            (asserts! (is-none (get-recipient-percentage split-id recipient)) err-already-exists)
            (map-set split-recipients
              { split-id: split-id, recipient: recipient }
              { percentage: percentage }
            )
            (add-recipient-to-list split-id recipient current-count)
            (ok split-id)
          )
        )
        (ok split-id)
      )
    )
    error (err error)
  )
)

(define-private (distribute-to-recipient-step (index uint) (result (response uint uint)))
  (match result
    split-id
    (let
      (
        (count (get count (get-recipient-count split-id)))
      )
      (if (< index count)
        (let
          (
            (recipient-data (unwrap-panic (get-recipient-at-index split-id index)))
            (recipient (get recipient recipient-data))
            (percentage-data (unwrap-panic (get-recipient-percentage split-id recipient)))
            (percentage (get percentage percentage-data))
            (total-amount (var-get current-total-amount))
            (share (/ (* total-amount percentage) u100))
          )
          (if (> share u0)
            (begin
              (try! (stx-transfer? share tx-sender recipient))
              (ok split-id)
            )
            (ok split-id)
          )
        )
        (ok split-id)
      )
    )
    error (err error)
  )
)

(define-public (create-split
    (name (string-ascii 50))
    (recipients (list 10 principal))
    (percentages (list 10 uint))
  )
  (let
    (
      (split-id (var-get next-split-id))
      (total-percentage (fold sum-percentages percentages u0))
    )
    (begin
      (asserts! (is-eq (len recipients) (len percentages)) err-invalid-split)
      (asserts! (> (len recipients) u0) err-invalid-split)
      (asserts! (is-eq total-percentage u100) err-invalid-percentage)
      
      (map-set splits
        { split-id: split-id }
        {
          creator: tx-sender,
          name: name,
          active: true
        }
      )
      (map-set recipient-count { split-id: split-id } { count: u0 })
      
      ;; Set context for iteration
      (var-set current-recipients recipients)
      (var-set current-percentages percentages)
      
      ;; Process recipients using fold instead of recursion
      (try! (fold process-recipient-step LIST-10 (ok split-id)))
      
      (var-set next-split-id (+ split-id u1))
      (ok split-id)
    )
  )
)

(define-public (execute-split (split-id uint))
  (let
    (
      (split-info (unwrap! (get-split split-id) err-not-found))
      (amount (stx-get-balance tx-sender))
    )
    (begin
      (asserts! (get active split-info) err-not-found)
      (asserts! (> amount u0) err-insufficient-amount)
      
      ;; Set context for iteration
      (var-set current-total-amount amount)
      
      ;; Distribute to recipients using fold instead of recursion
      (try! (fold distribute-to-recipient-step LIST-10 (ok split-id)))
      
      (ok true)
    )
  )
)

(define-public (deactivate-split (split-id uint))
  (let
    (
      (split-info (unwrap! (get-split split-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator split-info)) err-owner-only)
    (map-set splits
      { split-id: split-id }
      (merge split-info { active: false })
    )
    (ok true)
  )
)

(define-public (activate-split (split-id uint))
  (let
    (
      (split-info (unwrap! (get-split split-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator split-info)) err-owner-only)
    (map-set splits
      { split-id: split-id }
      (merge split-info { active: true })
    )
    (ok true)
  )
)