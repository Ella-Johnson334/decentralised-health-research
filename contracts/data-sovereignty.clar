;; Data Sovereignty Contract
;; Manages patient control over health data sharing with granular consent and privacy protection

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-consent-revoked (err u106))

;; Data Variables
(define-data-var total-patients uint u0)
(define-data-var total-researchers uint u0)
(define-data-var total-studies uint u0)
(define-data-var compensation-pool uint u0)

;; Data Maps

;; Patient registry
(define-map patients
  principal
  {
    data-hash: (buff 32),
    joined-at: uint,
    total-contributions: uint,
    total-compensation: uint,
    active: bool
  }
)

;; Researcher registry
(define-map researchers
  principal
  {
    institution: (string-ascii 100),
    verified: bool,
    registered-at: uint,
    active-studies: uint
  }
)

;; Research studies
(define-map studies
  uint
  {
    researcher: principal,
    title: (string-ascii 200),
    purpose: (string-ascii 500),
    compensation-per-patient: uint,
    enrolled-patients: uint,
    max-patients: uint,
    created-at: uint,
    active: bool
  }
)

;; Patient consent for specific studies
(define-map consent-records
  { patient: principal, study-id: uint }
  {
    granted-at: uint,
    data-fields: (list 10 (string-ascii 50)),
    revoked: bool,
    compensation-received: uint
  }
)

;; Data access logs
(define-map access-logs
  { study-id: uint, patient: principal, access-id: uint }
  {
    accessed-at: uint,
    researcher: principal,
    purpose: (string-ascii 200)
  }
)

;; Read-only functions

(define-read-only (get-patient (patient principal))
  (map-get? patients patient)
)

(define-read-only (get-researcher (researcher principal))
  (map-get? researchers researcher)
)

(define-read-only (get-study (study-id uint))
  (map-get? studies study-id)
)

(define-read-only (get-consent (patient principal) (study-id uint))
  (map-get? consent-records { patient: patient, study-id: study-id })
)

(define-read-only (get-total-patients)
  (var-get total-patients)
)

(define-read-only (get-total-researchers)
  (var-get total-researchers)
)

(define-read-only (get-total-studies)
  (var-get total-studies)
)

(define-read-only (get-compensation-pool)
  (var-get compensation-pool)
)

(define-read-only (check-consent-active (patient principal) (study-id uint))
  (match (map-get? consent-records { patient: patient, study-id: study-id })
    consent-record (and (not (get revoked consent-record)) true)
    false
  )
)

;; Public functions

;; Register as a patient
(define-public (register-patient (data-hash (buff 32)))
  (let
    (
      (patient tx-sender)
    )
    (asserts! (is-none (map-get? patients patient)) err-already-exists)
    (map-set patients patient
      {
        data-hash: data-hash,
        joined-at: stacks-block-height,
        total-contributions: u0,
        total-compensation: u0,
        active: true
      }
    )
    (var-set total-patients (+ (var-get total-patients) u1))
    (ok true)
  )
)

;; Register as a researcher
(define-public (register-researcher (institution (string-ascii 100)))
  (let
    (
      (researcher tx-sender)
    )
    (asserts! (is-none (map-get? researchers researcher)) err-already-exists)
    (map-set researchers researcher
      {
        institution: institution,
        verified: false,
        registered-at: stacks-block-height,
        active-studies: u0
      }
    )
    (var-set total-researchers (+ (var-get total-researchers) u1))
    (ok true)
  )
)

;; Verify a researcher (owner only)
(define-public (verify-researcher (researcher principal))
  (let
    (
      (researcher-data (unwrap! (map-get? researchers researcher) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set researchers researcher
      (merge researcher-data { verified: true })
    )
    (ok true)
  )
)

;; Create a research study
(define-public (create-study 
    (title (string-ascii 200))
    (purpose (string-ascii 500))
    (compensation-per-patient uint)
    (max-patients uint)
  )
  (let
    (
      (researcher tx-sender)
      (researcher-data (unwrap! (map-get? researchers researcher) err-unauthorized))
      (study-id (+ (var-get total-studies) u1))
    )
    (asserts! (get verified researcher-data) err-unauthorized)
    (asserts! (> compensation-per-patient u0) err-invalid-amount)
    (asserts! (> max-patients u0) err-invalid-amount)
    (map-set studies study-id
      {
        researcher: researcher,
        title: title,
        purpose: purpose,
        compensation-per-patient: compensation-per-patient,
        enrolled-patients: u0,
        max-patients: max-patients,
        created-at: stacks-block-height,
        active: true
      }
    )
    (map-set researchers researcher
      (merge researcher-data 
        { active-studies: (+ (get active-studies researcher-data) u1) }
      )
    )
    (var-set total-studies study-id)
    (ok study-id)
  )
)

;; Grant consent for a study
(define-public (grant-consent 
    (study-id uint)
    (data-fields (list 10 (string-ascii 50)))
  )
  (let
    (
      (patient tx-sender)
      (patient-data (unwrap! (map-get? patients patient) err-not-found))
      (study-data (unwrap! (map-get? studies study-id) err-not-found))
    )
    (asserts! (get active patient-data) err-unauthorized)
    (asserts! (get active study-data) err-not-found)
    (asserts! 
      (< (get enrolled-patients study-data) (get max-patients study-data))
      err-invalid-amount
    )
    (asserts! 
      (is-none (map-get? consent-records { patient: patient, study-id: study-id }))
      err-already-exists
    )
    (map-set consent-records { patient: patient, study-id: study-id }
      {
        granted-at: stacks-block-height,
        data-fields: data-fields,
        revoked: false,
        compensation-received: u0
      }
    )
    (map-set studies study-id
      (merge study-data 
        { enrolled-patients: (+ (get enrolled-patients study-data) u1) }
      )
    )
    (map-set patients patient
      (merge patient-data
        { total-contributions: (+ (get total-contributions patient-data) u1) }
      )
    )
    (ok true)
  )
)

;; Revoke consent for a study
(define-public (revoke-consent (study-id uint))
  (let
    (
      (patient tx-sender)
      (consent (unwrap! 
        (map-get? consent-records { patient: patient, study-id: study-id })
        err-not-found
      ))
    )
    (asserts! (not (get revoked consent)) err-consent-revoked)
    (map-set consent-records { patient: patient, study-id: study-id }
      (merge consent { revoked: true })
    )
    (ok true)
  )
)

;; Distribute compensation to patient
(define-public (distribute-compensation (patient principal) (study-id uint))
  (let
    (
      (researcher tx-sender)
      (study-data (unwrap! (map-get? studies study-id) err-not-found))
      (patient-data (unwrap! (map-get? patients patient) err-not-found))
      (consent (unwrap! 
        (map-get? consent-records { patient: patient, study-id: study-id })
        err-not-found
      ))
      (compensation (get compensation-per-patient study-data))
    )
    (asserts! (is-eq researcher (get researcher study-data)) err-unauthorized)
    (asserts! (not (get revoked consent)) err-consent-revoked)
    (asserts! (>= (var-get compensation-pool) compensation) err-insufficient-balance)
    (var-set compensation-pool (- (var-get compensation-pool) compensation))
    (map-set consent-records { patient: patient, study-id: study-id }
      (merge consent 
        { compensation-received: (+ (get compensation-received consent) compensation) }
      )
    )
    (map-set patients patient
      (merge patient-data
        { total-compensation: (+ (get total-compensation patient-data) compensation) }
      )
    )
    (ok compensation)
  )
)

;; Fund compensation pool (owner only)
(define-public (fund-compensation-pool (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (var-set compensation-pool (+ (var-get compensation-pool) amount))
    (ok true)
  )
)

;; Update patient data hash
(define-public (update-data-hash (new-hash (buff 32)))
  (let
    (
      (patient tx-sender)
      (patient-data (unwrap! (map-get? patients patient) err-not-found))
    )
    (map-set patients patient
      (merge patient-data { data-hash: new-hash })
    )
    (ok true)
  )
)

;; Deactivate study
(define-public (deactivate-study (study-id uint))
  (let
    (
      (researcher tx-sender)
      (study-data (unwrap! (map-get? studies study-id) err-not-found))
    )
    (asserts! (is-eq researcher (get researcher study-data)) err-unauthorized)
    (map-set studies study-id
      (merge study-data { active: false })
    )
    (ok true)
  )
)

;; title: data-sovereignty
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

