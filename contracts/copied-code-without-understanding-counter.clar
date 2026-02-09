;; title: copied-code-without-understanding-counter
;; version: 1.0.0
;; summary: Tracks code snippets copied without full understanding
;; description: A smart contract that records code snippets developers use successfully
;;              despite not fully comprehending them. Tracks sources, languages, and
;;              eventual understanding status.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-snippet-id (err u102))
(define-constant err-already-understood (err u103))
(define-constant err-invalid-source (err u104))
(define-constant err-invalid-language (err u105))

;; data vars
(define-data-var snippet-counter uint u0)
(define-data-var total-understood uint u0)
(define-data-var total-still-mysterious uint u0)

;; data maps
(define-map snippets
  { snippet-id: uint }
  {
    developer: principal,
    source: (string-ascii 256),
    language: (string-ascii 50),
    snippet-hash: (buff 32),
    timestamp: uint,
    understood: bool,
    usage-count: uint,
    success-rate: uint,
    understanding-timestamp: (optional uint)
  }
)

(define-map developer-stats
  { developer: principal }
  {
    total-snippets: uint,
    understood-snippets: uint,
    mysterious-snippets: uint,
    total-usage-count: uint,
    average-success-rate: uint
  }
)

(define-map source-stats
  { source: (string-ascii 256) }
  {
    snippet-count: uint,
    total-usage: uint
  }
)

;; private functions
(define-private (is-valid-source (source (string-ascii 256)))
  (> (len source) u0)
)

(define-private (is-valid-language (language (string-ascii 50)))
  (> (len language) u0)
)

(define-private (update-developer-stats-on-record (developer principal))
  (let
    (
      (current-stats (default-to
        { total-snippets: u0, understood-snippets: u0, mysterious-snippets: u0, 
          total-usage-count: u0, average-success-rate: u0 }
        (map-get? developer-stats { developer: developer })
      ))
    )
    (map-set developer-stats
      { developer: developer }
      (merge current-stats {
        total-snippets: (+ (get total-snippets current-stats) u1),
        mysterious-snippets: (+ (get mysterious-snippets current-stats) u1)
      })
    )
  )
)

(define-private (update-developer-stats-on-understanding (developer principal))
  (let
    (
      (current-stats (unwrap-panic (map-get? developer-stats { developer: developer })))
    )
    (map-set developer-stats
      { developer: developer }
      (merge current-stats {
        understood-snippets: (+ (get understood-snippets current-stats) u1),
        mysterious-snippets: (- (get mysterious-snippets current-stats) u1)
      })
    )
  )
)

(define-private (update-source-stats (source (string-ascii 256)))
  (let
    (
      (current-stats (default-to
        { snippet-count: u0, total-usage: u0 }
        (map-get? source-stats { source: source })
      ))
    )
    (map-set source-stats
      { source: source }
      {
        snippet-count: (+ (get snippet-count current-stats) u1),
        total-usage: (get total-usage current-stats)
      }
    )
  )
)

;; public functions
(define-public (record-snippet 
    (source (string-ascii 256))
    (language (string-ascii 50))
    (snippet-hash (buff 32))
  )
  (let
    (
      (snippet-id (+ (var-get snippet-counter) u1))
      (current-block stacks-block-height)
    )
    (asserts! (is-valid-source source) err-invalid-source)
    (asserts! (is-valid-language language) err-invalid-language)
    
    (map-set snippets
      { snippet-id: snippet-id }
      {
        developer: tx-sender,
        source: source,
        language: language,
        snippet-hash: snippet-hash,
        timestamp: current-block,
        understood: false,
        usage-count: u1,
        success-rate: u100,
        understanding-timestamp: none
      }
    )
    
    (var-set snippet-counter snippet-id)
    (var-set total-still-mysterious (+ (var-get total-still-mysterious) u1))
    (update-developer-stats-on-record tx-sender)
    (update-source-stats source)
    
    (ok snippet-id)
  )
)

(define-public (update-understanding (snippet-id uint))
  (let
    (
      (snippet (unwrap! (map-get? snippets { snippet-id: snippet-id }) err-not-found))
      (current-block stacks-block-height)
    )
    (asserts! (is-eq (get developer snippet) tx-sender) err-owner-only)
    (asserts! (not (get understood snippet)) err-already-understood)
    
    (map-set snippets
      { snippet-id: snippet-id }
      (merge snippet {
        understood: true,
        understanding-timestamp: (some current-block)
      })
    )
    
    (var-set total-understood (+ (var-get total-understood) u1))
    (var-set total-still-mysterious (- (var-get total-still-mysterious) u1))
    (update-developer-stats-on-understanding tx-sender)
    
    (ok true)
  )
)

(define-public (increment-usage (snippet-id uint))
  (let
    (
      (snippet (unwrap! (map-get? snippets { snippet-id: snippet-id }) err-not-found))
    )
    (asserts! (is-eq (get developer snippet) tx-sender) err-owner-only)
    
    (map-set snippets
      { snippet-id: snippet-id }
      (merge snippet {
        usage-count: (+ (get usage-count snippet) u1)
      })
    )
    
    (ok true)
  )
)

(define-public (update-success-rate (snippet-id uint) (new-rate uint))
  (let
    (
      (snippet (unwrap! (map-get? snippets { snippet-id: snippet-id }) err-not-found))
    )
    (asserts! (is-eq (get developer snippet) tx-sender) err-owner-only)
    (asserts! (<= new-rate u100) (err u106))
    
    (map-set snippets
      { snippet-id: snippet-id }
      (merge snippet {
        success-rate: new-rate
      })
    )
    
    (ok true)
  )
)

;; read only functions
(define-read-only (get-snippet (snippet-id uint))
  (ok (map-get? snippets { snippet-id: snippet-id }))
)

(define-read-only (get-total-snippets)
  (ok (var-get snippet-counter))
)

(define-read-only (get-total-understood)
  (ok (var-get total-understood))
)

(define-read-only (get-total-mysterious)
  (ok (var-get total-still-mysterious))
)

(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-stats { developer: developer }))
)

(define-read-only (get-source-stats (source (string-ascii 256)))
  (ok (map-get? source-stats { source: source }))
)

(define-read-only (get-understanding-ratio)
  (let
    (
      (total (var-get snippet-counter))
      (understood (var-get total-understood))
    )
    (if (is-eq total u0)
      (ok u0)
      (ok (/ (* understood u100) total))
    )
  )
)

(define-read-only (is-snippet-understood (snippet-id uint))
  (match (map-get? snippets { snippet-id: snippet-id })
    snippet (ok (get understood snippet))
    err-not-found
  )
)
