;; title: senior-dev-near-me-panic-level
;; version: 1.0.0
;; summary: Measures developer anxiety when senior devs review code
;; description: A smart contract that tracks panic events and anxiety levels
;;              when senior developers are nearby or reviewing pull requests.
;;              Provides metrics and historical analysis of developer anxiety patterns.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-panic-id (err u202))
(define-constant err-invalid-panic-level (err u203))
(define-constant err-invalid-pr-number (err u204))
(define-constant err-unauthorized (err u205))

;; panic level thresholds
(define-constant panic-level-calm u0)
(define-constant panic-level-mild u25)
(define-constant panic-level-moderate u50)
(define-constant panic-level-high u75)
(define-constant panic-level-extreme u100)

;; data vars
(define-data-var panic-event-counter uint u0)
(define-data-var total-panic-events uint u0)
(define-data-var global-average-panic uint u0)

;; data maps
(define-map panic-events
  { event-id: uint }
  {
    developer: principal,
    panic-level: uint,
    pr-number: uint,
    senior-dev: (optional principal),
    timestamp: uint,
    duration-blocks: uint,
    trigger-type: (string-ascii 50),
    resolution-status: (string-ascii 50),
    notes: (string-ascii 256)
  }
)

(define-map developer-panic-stats
  { developer: principal }
  {
    total-events: uint,
    total-panic-sum: uint,
    average-panic: uint,
    highest-panic: uint,
    lowest-panic: uint,
    calm-events: uint,
    extreme-events: uint
  }
)

(define-map pr-panic-correlation
  { pr-number: uint }
  {
    panic-events: uint,
    average-panic: uint,
    highest-panic: uint
  }
)

(define-map senior-dev-impact
  { senior-dev: principal }
  {
    reviews-conducted: uint,
    average-panic-caused: uint,
    total-panic-sum: uint
  }
)

;; private functions
(define-private (is-valid-panic-level (level uint))
  (<= level u100)
)

(define-private (is-valid-pr-number (pr-num uint))
  (> pr-num u0)
)

(define-private (classify-panic-level (level uint))
  (if (< level panic-level-mild)
    "calm"
    (if (< level panic-level-moderate)
      "mild"
      (if (< level panic-level-high)
        "moderate"
        (if (< level panic-level-extreme)
          "high"
          "extreme"
        )
      )
    )
  )
)

(define-private (update-developer-panic-stats (developer principal) (panic-level uint))
  (let
    (
      (current-stats (default-to
        { total-events: u0, total-panic-sum: u0, average-panic: u0,
          highest-panic: u0, lowest-panic: u100, calm-events: u0, extreme-events: u0 }
        (map-get? developer-panic-stats { developer: developer })
      ))
      (new-total-events (+ (get total-events current-stats) u1))
      (new-panic-sum (+ (get total-panic-sum current-stats) panic-level))
      (new-average (/ new-panic-sum new-total-events))
      (new-highest (if (> panic-level (get highest-panic current-stats)) panic-level (get highest-panic current-stats)))
      (new-lowest (if (< panic-level (get lowest-panic current-stats)) panic-level (get lowest-panic current-stats)))
      (new-calm (if (< panic-level panic-level-mild) (+ (get calm-events current-stats) u1) (get calm-events current-stats)))
      (new-extreme (if (>= panic-level panic-level-extreme) (+ (get extreme-events current-stats) u1) (get extreme-events current-stats)))
    )
    (map-set developer-panic-stats
      { developer: developer }
      {
        total-events: new-total-events,
        total-panic-sum: new-panic-sum,
        average-panic: new-average,
        highest-panic: new-highest,
        lowest-panic: new-lowest,
        calm-events: new-calm,
        extreme-events: new-extreme
      }
    )
  )
)

(define-private (update-pr-panic-correlation (pr-number uint) (panic-level uint))
  (let
    (
      (current-stats (default-to
        { panic-events: u0, average-panic: u0, highest-panic: u0 }
        (map-get? pr-panic-correlation { pr-number: pr-number })
      ))
      (new-event-count (+ (get panic-events current-stats) u1))
      (new-panic-sum (+ (* (get average-panic current-stats) (get panic-events current-stats)) panic-level))
      (new-average (/ new-panic-sum new-event-count))
      (new-highest (if (> panic-level (get highest-panic current-stats)) panic-level (get highest-panic current-stats)))
    )
    (map-set pr-panic-correlation
      { pr-number: pr-number }
      {
        panic-events: new-event-count,
        average-panic: new-average,
        highest-panic: new-highest
      }
    )
  )
)

(define-private (update-senior-dev-impact (senior-dev principal) (panic-level uint))
  (let
    (
      (current-stats (default-to
        { reviews-conducted: u0, average-panic-caused: u0, total-panic-sum: u0 }
        (map-get? senior-dev-impact { senior-dev: senior-dev })
      ))
      (new-reviews (+ (get reviews-conducted current-stats) u1))
      (new-panic-sum (+ (get total-panic-sum current-stats) panic-level))
      (new-average (/ new-panic-sum new-reviews))
    )
    (map-set senior-dev-impact
      { senior-dev: senior-dev }
      {
        reviews-conducted: new-reviews,
        average-panic-caused: new-average,
        total-panic-sum: new-panic-sum
      }
    )
  )
)

;; public functions
(define-public (record-panic-event
    (panic-level uint)
    (pr-number uint)
    (senior-dev (optional principal))
    (trigger-type (string-ascii 50))
    (notes (string-ascii 256))
  )
  (let
    (
      (event-id (+ (var-get panic-event-counter) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-valid-panic-level panic-level) err-invalid-panic-level)
    (asserts! (is-valid-pr-number pr-number) err-invalid-pr-number)
    
    (map-set panic-events
      { event-id: event-id }
      {
        developer: tx-sender,
        panic-level: panic-level,
        pr-number: pr-number,
        senior-dev: senior-dev,
        timestamp: current-block,
        duration-blocks: u0,
        trigger-type: trigger-type,
        resolution-status: "ongoing",
        notes: notes
      }
    )
    
    (var-set panic-event-counter event-id)
    (var-set total-panic-events (+ (var-get total-panic-events) u1))
    
    (update-developer-panic-stats tx-sender panic-level)
    (update-pr-panic-correlation pr-number panic-level)
    
    (match senior-dev
      senior (update-senior-dev-impact senior panic-level)
      true
    )
    
    (ok event-id)
  )
)

(define-public (resolve-panic-event (event-id uint) (resolution-status (string-ascii 50)))
  (let
    (
      (event (unwrap! (map-get? panic-events { event-id: event-id }) err-not-found))
      (current-block stacks-block-height)
      (duration (- current-block (get timestamp event)))
    )
    (asserts! (is-eq (get developer event) tx-sender) err-owner-only)
    
    (map-set panic-events
      { event-id: event-id }
      (merge event {
        duration-blocks: duration,
        resolution-status: resolution-status
      })
    )
    
    (ok true)
  )
)

;; read only functions
(define-read-only (get-panic-event (event-id uint))
  (ok (map-get? panic-events { event-id: event-id }))
)

(define-read-only (get-panic-level (event-id uint))
  (match (map-get? panic-events { event-id: event-id })
    event (ok (get panic-level event))
    err-not-found
  )
)

(define-read-only (get-developer-panic-stats (developer principal))
  (ok (map-get? developer-panic-stats { developer: developer }))
)

(define-read-only (calculate-average-panic (developer principal))
  (match (map-get? developer-panic-stats { developer: developer })
    stats (ok (get average-panic stats))
    (ok u0)
  )
)

(define-read-only (get-pr-panic-stats (pr-number uint))
  (ok (map-get? pr-panic-correlation { pr-number: pr-number }))
)

(define-read-only (get-senior-dev-impact (senior-dev principal))
  (ok (map-get? senior-dev-impact { senior-dev: senior-dev }))
)

(define-read-only (get-total-panic-events)
  (ok (var-get total-panic-events))
)

(define-read-only (get-global-average-panic)
  (ok (var-get global-average-panic))
)

(define-read-only (get-panic-classification (panic-level uint))
  (ok (classify-panic-level panic-level))
)

(define-read-only (is-extreme-panic (event-id uint))
  (match (map-get? panic-events { event-id: event-id })
    event (ok (>= (get panic-level event) panic-level-extreme))
    err-not-found
  )
)
