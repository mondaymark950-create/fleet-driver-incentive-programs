(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_NOT_FOUND (err u2))

(define-map drivers
  { id: uint }
  { name: (string-ascii 32), manager: principal, points: uint, tier: (string-ascii 16) }
)

(define-map performance-metrics
  { driver-id: uint }
  { safety-score: uint, efficiency-score: uint, on-time-rate: uint }
)

(define-map rewards
  { driver-id: uint, reward-id: uint }
  { points-earned: uint, reward-type: (string-ascii 32), redeemed: bool }
)

(define-map recognition
  { driver-id: uint }
  { achievements: uint, badges: uint, last-recognition: uint }
)

(define-read-only (get-driver (id uint))
  (map-get? drivers { id: id })
)

(define-read-only (get-metrics (driver-id uint))
  (map-get? performance-metrics { driver-id: driver-id })
)

(define-read-only (get-reward (driver-id uint) (reward-id uint))
  (map-get? rewards { driver-id: driver-id, reward-id: reward-id })
)

(define-read-only (get-recognition (driver-id uint))
  (map-get? recognition { driver-id: driver-id })
)

(define-public (enroll-driver (id uint) (name (string-ascii 32)))
  (begin
    (map-insert drivers
      { id: id }
      { name: name, manager: tx-sender, points: u0, tier: "bronze" }
    )
    (ok id)
  )
)

(define-public (track-performance (driver-id uint) (safety uint) (efficiency uint) (on-time uint))
  (let
    ((driver (unwrap! (map-get? drivers { id: driver-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager driver)) ERR_UNAUTHORIZED)
    (map-insert performance-metrics
      { driver-id: driver-id }
      { safety-score: safety, efficiency-score: efficiency, on-time-rate: on-time }
    )
    (ok true)
  )
)

(define-public (allocate-reward (driver-id uint) (reward-id uint) (points uint) (reward-type (string-ascii 32)))
  (let
    ((driver (unwrap! (map-get? drivers { id: driver-id }) ERR_NOT_FOUND)))
    (map-insert rewards
      { driver-id: driver-id, reward-id: reward-id }
      { points-earned: points, reward-type: reward-type, redeemed: false }
    )
    (map-set drivers
      { id: driver-id }
      { name: (get name driver), manager: (get manager driver), points: (+ (get points driver) points), tier: (get tier driver) }
    )
    (ok true)
  )
)

(define-public (record-achievement (driver-id uint) (achievement-type (string-ascii 32)))
  (let
    ((recognition (unwrap! (map-get? recognition { driver-id: driver-id }) ERR_NOT_FOUND)))
    (map-set recognition
      { driver-id: driver-id }
      { achievements: (+ (get achievements recognition) u1), badges: (get badges recognition), last-recognition: block-height }
    )
    (ok true)
  )
)

(define-public (update-tier (driver-id uint) (new-tier (string-ascii 16)))
  (let
    ((driver (unwrap! (map-get? drivers { id: driver-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager driver)) ERR_UNAUTHORIZED)
    (map-set drivers
      { id: driver-id }
      { name: (get name driver), manager: (get manager driver), points: (get points driver), tier: new-tier }
    )
    (ok true)
  )
)

(define-public (redeem-reward (driver-id uint) (reward-id uint))
  (let
    ((reward (unwrap! (map-get? rewards { driver-id: driver-id, reward-id: reward-id }) ERR_NOT_FOUND)))
    (map-set rewards
      { driver-id: driver-id, reward-id: reward-id }
      { points-earned: (get points-earned reward), reward-type: (get reward-type reward), redeemed: true }
    )
    (ok true)
  )
)


;; title: incentive-tracker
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

