;; Beyond-Use-Date Manager Contract
;; Manages pharmaceutical compound expiration dates, storage conditions, and USP compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-expired (err u104))
(define-constant err-invalid-storage (err u105))
(define-constant err-invalid-date (err u106))
(define-constant err-not-pharmacist (err u107))

;; Storage condition types
(define-constant storage-room-temp u1)
(define-constant storage-refrigerated u2)
(define-constant storage-frozen u3)
(define-constant storage-controlled u4)

;; Compound status types
(define-constant status-active u1)
(define-constant status-expired u2)
(define-constant status-recalled u3)
(define-constant status-quarantined u4)

;; Data Variables
(define-data-var compound-nonce uint u0)
(define-data-var pharmacist-nonce uint u0)

;; Data Maps

;; Pharmacist registry
(define-map pharmacists
  principal
  {
    license-number: (string-ascii 50),
    registered-at: uint,
    is-active: bool
  }
)

;; Compound records
(define-map compounds
  uint
  {
    compound-id: uint,
    pharmacist: principal,
    formulation-name: (string-utf8 100),
    preparation-date: uint,
    beyond-use-date: uint,
    storage-type: uint,
    temperature-min: int,
    temperature-max: int,
    status: uint,
    lot-number: (string-ascii 50),
    ingredient-count: uint,
    is-sterile: bool,
    usp-chapter: uint
  }
)

;; Storage condition logs
(define-map storage-logs
  { compound-id: uint, log-index: uint }
  {
    timestamp: uint,
    temperature: int,
    humidity: uint,
    inspector: principal,
    compliant: bool,
    notes: (string-utf8 200)
  }
)

;; Ingredient stability data
(define-map ingredient-stability
  (string-utf8 100)
  {
    stability-days: uint,
    requires-refrigeration: bool,
    light-sensitive: bool,
    moisture-sensitive: bool
  }
)

;; Quality control results
(define-map quality-checks
  { compound-id: uint, check-index: uint }
  {
    check-date: uint,
    ph-value: uint,
    sterility-passed: bool,
    potency-percent: uint,
    inspector: principal,
    approved: bool
  }
)

;; Compound usage log
(define-map compound-usage
  { compound-id: uint }
  {
    total-dispensed: uint,
    last-dispensed: uint,
    patient-count: uint
  }
)

;; Storage monitoring count per compound
(define-map storage-log-count
  uint
  uint
)

;; Quality check count per compound
(define-map quality-check-count
  uint
  uint
)

;; Read-only functions

(define-read-only (get-compound (compound-id uint))
  (map-get? compounds compound-id)
)

(define-read-only (get-pharmacist (pharmacist principal))
  (map-get? pharmacists pharmacist)
)

(define-read-only (get-storage-log (compound-id uint) (log-index uint))
  (map-get? storage-logs { compound-id: compound-id, log-index: log-index })
)

(define-read-only (get-quality-check (compound-id uint) (check-index uint))
  (map-get? quality-checks { compound-id: compound-id, check-index: check-index })
)

(define-read-only (get-ingredient-stability (ingredient-name (string-utf8 100)))
  (map-get? ingredient-stability ingredient-name)
)

(define-read-only (get-compound-usage (compound-id uint))
  (map-get? compound-usage { compound-id: compound-id })
)

(define-read-only (is-compound-expired (compound-id uint) (current-date uint))
  (match (map-get? compounds compound-id)
    compound-data (ok (>= current-date (get beyond-use-date compound-data)))
    err-not-found
  )
)

(define-read-only (is-pharmacist-registered (pharmacist principal))
  (match (map-get? pharmacists pharmacist)
    pharmacist-data (ok (get is-active pharmacist-data))
    (ok false)
  )
)

(define-read-only (check-storage-compliance (compound-id uint) (temperature int))
  (match (map-get? compounds compound-id)
    compound-data 
      (ok (and 
        (>= temperature (get temperature-min compound-data))
        (<= temperature (get temperature-max compound-data))
      ))
    err-not-found
  )
)

(define-read-only (get-current-compound-nonce)
  (ok (var-get compound-nonce))
)

;; Public functions

(define-public (register-pharmacist (license-number (string-ascii 50)))
  (let
    (
      (pharmacist tx-sender)
    )
    (asserts! (is-none (map-get? pharmacists pharmacist)) err-already-exists)
    (ok (map-set pharmacists
      pharmacist
      {
        license-number: license-number,
        registered-at: block-height,
        is-active: true
      }
    ))
  )
)

(define-public (deactivate-pharmacist (pharmacist principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? pharmacists pharmacist)
      pharmacist-data
        (ok (map-set pharmacists
          pharmacist
          (merge pharmacist-data { is-active: false })
        ))
      err-not-found
    )
  )
)

(define-public (register-compound 
  (formulation-name (string-utf8 100))
  (preparation-date uint)
  (beyond-use-date uint)
  (storage-type uint)
  (temperature-min int)
  (temperature-max int)
  (lot-number (string-ascii 50))
  (ingredient-count uint)
  (is-sterile bool)
  (usp-chapter uint)
)
  (let
    (
      (compound-id (+ (var-get compound-nonce) u1))
      (pharmacist tx-sender)
    )
    (asserts! (>= beyond-use-date preparation-date) err-invalid-date)
    (match (map-get? pharmacists pharmacist)
      pharmacist-data
        (begin
          (asserts! (get is-active pharmacist-data) err-not-pharmacist)
          (map-set compounds
            compound-id
            {
              compound-id: compound-id,
              pharmacist: pharmacist,
              formulation-name: formulation-name,
              preparation-date: preparation-date,
              beyond-use-date: beyond-use-date,
              storage-type: storage-type,
              temperature-min: temperature-min,
              temperature-max: temperature-max,
              status: status-active,
              lot-number: lot-number,
              ingredient-count: ingredient-count,
              is-sterile: is-sterile,
              usp-chapter: usp-chapter
            }
          )
          (map-set compound-usage
            { compound-id: compound-id }
            {
              total-dispensed: u0,
              last-dispensed: u0,
              patient-count: u0
            }
          )
          (var-set compound-nonce compound-id)
          (ok compound-id)
        )
      err-not-pharmacist
    )
  )
)

(define-public (log-storage-condition 
  (compound-id uint)
  (temperature int)
  (humidity uint)
  (compliant bool)
  (notes (string-utf8 200))
)
  (let
    (
      (log-count (default-to u0 (map-get? storage-log-count compound-id)))
      (log-index (+ log-count u1))
    )
    (asserts! (is-some (map-get? compounds compound-id)) err-not-found)
    (map-set storage-logs
      { compound-id: compound-id, log-index: log-index }
      {
        timestamp: block-height,
        temperature: temperature,
        humidity: humidity,
        inspector: tx-sender,
        compliant: compliant,
        notes: notes
      }
    )
    (map-set storage-log-count compound-id log-index)
    (ok log-index)
  )
)

(define-public (record-quality-check
  (compound-id uint)
  (ph-value uint)
  (sterility-passed bool)
  (potency-percent uint)
  (approved bool)
)
  (let
    (
      (check-count (default-to u0 (map-get? quality-check-count compound-id)))
      (check-index (+ check-count u1))
    )
    (asserts! (is-some (map-get? compounds compound-id)) err-not-found)
    (match (map-get? pharmacists tx-sender)
      pharmacist-data
        (begin
          (asserts! (get is-active pharmacist-data) err-not-pharmacist)
          (map-set quality-checks
            { compound-id: compound-id, check-index: check-index }
            {
              check-date: block-height,
              ph-value: ph-value,
              sterility-passed: sterility-passed,
              potency-percent: potency-percent,
              inspector: tx-sender,
              approved: approved
            }
          )
          (map-set quality-check-count compound-id check-index)
          (ok check-index)
        )
      err-not-pharmacist
    )
  )
)

(define-public (update-compound-status (compound-id uint) (new-status uint))
  (match (map-get? compounds compound-id)
    compound-data
      (begin
        (asserts! (or 
          (is-eq tx-sender (get pharmacist compound-data))
          (is-eq tx-sender contract-owner)
        ) err-unauthorized)
        (ok (map-set compounds
          compound-id
          (merge compound-data { status: new-status })
        ))
      )
    err-not-found
  )
)

(define-public (record-compound-dispensing (compound-id uint))
  (match (map-get? compounds compound-id)
    compound-data
      (begin
        (asserts! (is-eq (get status compound-data) status-active) err-expired)
        (asserts! (< block-height (get beyond-use-date compound-data)) err-expired)
        (match (map-get? compound-usage { compound-id: compound-id })
          usage-data
            (ok (map-set compound-usage
              { compound-id: compound-id }
              {
                total-dispensed: (+ (get total-dispensed usage-data) u1),
                last-dispensed: block-height,
                patient-count: (+ (get patient-count usage-data) u1)
              }
            ))
          err-not-found
        )
      )
    err-not-found
  )
)

(define-public (add-ingredient-stability
  (ingredient-name (string-utf8 100))
  (stability-days uint)
  (requires-refrigeration bool)
  (light-sensitive bool)
  (moisture-sensitive bool)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set ingredient-stability
      ingredient-name
      {
        stability-days: stability-days,
        requires-refrigeration: requires-refrigeration,
        light-sensitive: light-sensitive,
        moisture-sensitive: moisture-sensitive
      }
    ))
  )
)

(define-public (mark-compound-expired (compound-id uint))
  (match (map-get? compounds compound-id)
    compound-data
      (begin
        (asserts! (>= block-height (get beyond-use-date compound-data)) err-invalid-date)
        (ok (map-set compounds
          compound-id
          (merge compound-data { status: status-expired })
        ))
      )
    err-not-found
  )
)

(define-public (recall-compound (compound-id uint) (reason (string-utf8 200)))
  (match (map-get? compounds compound-id)
    compound-data
      (begin
        (asserts! (or 
          (is-eq tx-sender (get pharmacist compound-data))
          (is-eq tx-sender contract-owner)
        ) err-unauthorized)
        (ok (map-set compounds
          compound-id
          (merge compound-data { status: status-recalled })
        ))
      )
    err-not-found
  )
)


;; title: beyond-use-date-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

