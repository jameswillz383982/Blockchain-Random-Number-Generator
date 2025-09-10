;; VRF Oracle - A trustless random number generator
;; For fair lotteries and gaming applications

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_SEED (err u101))
(define-constant ERR_INVALID_PROOF (err u102))
(define-constant ERR_ALREADY_COMMITTED (err u103))

;; Data variables
(define-data-var oracle-owner principal tx-sender)
(define-map commitments 
  { request-id: uint }
  { 
    seed-hash: (buff 32),
    fulfilled: bool,
    result: (optional uint)
  }
)

(define-map request-metadata
  { request-id: uint }
  {
    requester: principal,
    min: uint,
    max: uint
  }
)

(define-data-var request-counter uint u0)

;; Read-only functions
(define-read-only (get-owner)
  (var-get oracle-owner)
)

(define-read-only (get-commitment (request-id uint))
  (map-get? commitments { request-id: request-id })
)

(define-read-only (get-request-metadata (request-id uint))
  (map-get? request-metadata { request-id: request-id })
)

;; Generate a random number between min and max (inclusive)
(define-read-only (scale-random (random-value uint) (min uint) (max uint))
  (let
    (
      (range (+ u1 (- max min)))
      (scaled-random (+ min (mod random-value range)))
    )
    scaled-random
  )
)

;; Verify the VRF proof
(define-read-only (verify-vrf-proof (seed (buff 32)) (proof (buff 64)) (expected-hash (buff 32)))
  ;; In production, this would use proper cryptographic verification
  (is-eq (sha256 seed) expected-hash)
)

;; Public functions
;; Request a random number
(define-public (request-randomness (min uint) (max uint) (user-seed (buff 32)))
  (let
    (
      (request-id (var-get request-counter))
      (seed-hash (sha256 user-seed))
    )
    ;; Store the commitment
    (map-set commitments
      { request-id: request-id }
      {
        seed-hash: seed-hash,
        fulfilled: false,
        result: none
      }
    )
    
    ;; Store metadata
    (map-set request-metadata
      { request-id: request-id }
      {
        requester: tx-sender,
        min: min,
        max: max
      }
    )
    
    ;; Increment the counter
    (var-set request-counter (+ request-id u1))
    
    ;; Return the request ID
    (ok request-id)
  )
)

;; Fulfill a random number request
(define-public (fulfill-randomness (request-id uint) (seed (buff 32)) (proof (buff 64)))
  (let
    (
      (commitment (unwrap! (get-commitment request-id) ERR_INVALID_SEED))
      (metadata (unwrap! (get-request-metadata request-id) ERR_INVALID_SEED))
      (seed-hash (get seed-hash commitment))
    )
    ;; Check authorization
    (asserts! (is-eq tx-sender (var-get oracle-owner)) ERR_UNAUTHORIZED)
    
    ;; Check if already fulfilled
    (asserts! (not (get fulfilled commitment)) ERR_ALREADY_COMMITTED)
    
    ;; Verify the proof
    (asserts! (verify-vrf-proof seed proof seed-hash) ERR_INVALID_PROOF)
    
    ;; Generate random number from seed
    (let
      (
        ;; Convert the 32-byte seed to a 16-byte buffer for buff-to-uint-le
        (seed-16 (unwrap-panic (as-max-len? (unwrap-panic (slice? seed u0 u16)) u16)))
        (random-value (buff-to-uint-le seed-16))
        (scaled-random (scale-random random-value (get min metadata) (get max metadata)))
      )
      
      ;; Update the commitment
      (map-set commitments
        { request-id: request-id }
        (merge commitment { 
          fulfilled: true,
          result: (some scaled-random)
        })
      )
      
      ;; Return the random number
      (ok scaled-random)
    )
  )
)

;; Transfer ownership
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get oracle-owner)) ERR_UNAUTHORIZED)
    (var-set oracle-owner new-owner)
    (ok true)
  )
)