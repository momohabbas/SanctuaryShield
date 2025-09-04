;; SanctuaryShield Smart Contract
;; A mystical sanctuary protection system for sacred artifacts on Stacks blockchain

;; Sanctuary oracle
(define-constant sanctuary-oracle tx-sender)

;; Error codes
(define-constant err-oracle-only (err u300))
(define-constant err-artifact-missing (err u301))
(define-constant err-blessing-denied (err u302))
(define-constant err-essence-depleted (err u303))
(define-constant err-invalid-offering (err u304))
(define-constant err-ward-exists (err u305))
(define-constant err-sentinel-dormant (err u306))
(define-constant err-ritual-cooling (err u307))
(define-constant err-invalid-sentinel (err u308))

;; Sacred sentinels structure
(define-map sacred-sentinels
  { sentinel-id: uint }
  {
    shrine-keeper: principal,
    sentinel-spirit: principal,
    is-awakened: bool,
    summoned-time: uint,
    last-vigil: uint,
    divine-tier: uint
  }
)

;; Protected artifacts mapping
(define-map protected-artifacts
  { artifact-id: uint }
  {
    shrine-keeper: principal,
    sentinel-id: uint,
    artifact-essence: (string-ascii 50),
    divine-power: uint,
    consecration-time: uint,
    is-warded: bool
  }
)

;; Sentinel blessings
(define-map sentinel-blessings
  { sentinel-id: uint, blessing-type: (string-ascii 20) }
  { bestowed: bool, blessed-at: uint }
)

;; Sacred witnesses
(define-map sacred-witnesses
  { shrine-keeper: principal, witness-id: uint }
  { witness-spirit: principal, witness-domain: (string-ascii 20) }
)

;; Sanctuary annals
(define-map sanctuary-annals
  { annal-id: uint }
  {
    ritual-type: (string-ascii 50),
    performed-by: principal,
    ritual-time: uint,
    sentinel-id: (optional uint),
    sacred-words: (string-ascii 200)
  }
)

;; Data variables
(define-data-var sentinel-count uint u0)
(define-data-var artifact-count uint u0)
(define-data-var annal-count uint u0)
(define-data-var sanctuary-sealed bool false)
(define-data-var apocalypse-mode bool false)
(define-data-var ritual-cooldown uint u144) ;; ~24 hours in blocks

;; Sacred treasury for offerings
(define-data-var sacred-treasury uint u0)

;; Read-only functions

;; Get sentinel details
(define-read-only (get-sacred-sentinel (sentinel-id uint))
  (map-get? sacred-sentinels { sentinel-id: sentinel-id })
)

;; Get protected artifact details
(define-read-only (get-protected-artifact (artifact-id uint))
  (map-get? protected-artifacts { artifact-id: artifact-id })
)

;; Check if sentinel has specific blessing
(define-read-only (has-blessing (sentinel-id uint) (blessing-type (string-ascii 20)))
  (match (map-get? sentinel-blessings { sentinel-id: sentinel-id, blessing-type: blessing-type })
    entry (get bestowed entry)
    false
  )
)

;; Get sanctuary status
(define-read-only (get-sanctuary-status)
  {
    sealed: (var-get sanctuary-sealed),
    apocalypse-mode: (var-get apocalypse-mode),
    total-sentinels: (var-get sentinel-count),
    total-artifacts: (var-get artifact-count),
    sacred-treasury: (var-get sacred-treasury)
  }
)

;; Get sanctuary annal
(define-read-only (get-sanctuary-annal (annal-id uint))
  (map-get? sanctuary-annals { annal-id: annal-id })
)

;; Check if address is sanctuary oracle
(define-read-only (is-sanctuary-oracle (address principal))
  (is-eq address sanctuary-oracle)
)

;; Private functions

;; Inscribe ritual in annals
(define-private (inscribe-ritual 
  (ritual-type (string-ascii 50)) 
  (performed-by principal) 
  (sentinel-id (optional uint)) 
  (sacred-words (string-ascii 200))
)
  (let
    (
      (current-annal-id (+ (var-get annal-count) u1))
    )
    (map-set sanctuary-annals
      { annal-id: current-annal-id }
      {
        ritual-type: ritual-type,
        performed-by: performed-by,
        ritual-time: stacks-block-height,
        sentinel-id: sentinel-id,
        sacred-words: sacred-words
      }
    )
    (var-set annal-count current-annal-id)
    (ok current-annal-id)
  )
)

;; Validate sentinel exists and is awakened
(define-private (validate-sacred-sentinel (sentinel-id uint))
  (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
    sentinel-data
      (if (get is-awakened sentinel-data)
        (ok true)
        err-sentinel-dormant
      )
    err-artifact-missing
  )
)

;; Public functions

;; Summon a new sacred sentinel
(define-public (summon-sentinel (sentinel-spirit principal) (divine-tier uint))
  (let
    (
      (new-sentinel-id (+ (var-get sentinel-count) u1))
    )
    (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
    (asserts! (> divine-tier u0) err-invalid-offering)
    (asserts! (<= divine-tier u5) err-invalid-offering)
    
    (map-set sacred-sentinels
      { sentinel-id: new-sentinel-id }
      {
        shrine-keeper: tx-sender,
        sentinel-spirit: sentinel-spirit,
        is-awakened: true,
        summoned-time: stacks-block-height,
        last-vigil: stacks-block-height,
        divine-tier: divine-tier
      }
    )
    
    ;; Grant basic blessings
    (map-set sentinel-blessings
      { sentinel-id: new-sentinel-id, blessing-type: "observe" }
      { bestowed: true, blessed-at: stacks-block-height }
    )
    
    (var-set sentinel-count new-sentinel-id)
    
    ;; Inscribe the ritual
    (unwrap-panic (inscribe-ritual 
      "sentinel-summoned" 
      tx-sender 
      (some new-sentinel-id) 
      "Sacred sentinel awakened to guard"
    ))
    
    (ok new-sentinel-id)
  )
)

;; Awaken/Slumber sentinel state
(define-public (toggle-sentinel-awakening (sentinel-id uint))
  (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
    sentinel-data
      (begin
        (asserts! (is-eq tx-sender (get shrine-keeper sentinel-data)) err-blessing-denied)
        (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
        
        (map-set sacred-sentinels
          { sentinel-id: sentinel-id }
          (merge sentinel-data { 
            is-awakened: (not (get is-awakened sentinel-data)),
            last-vigil: stacks-block-height
          })
        )
        
        (unwrap-panic (inscribe-ritual 
          "sentinel-state-changed" 
          tx-sender 
          (some sentinel-id) 
          "Sentinel awakening state altered"
        ))
        
        (ok true)
      )
    err-artifact-missing
  )
)

;; Consecrate an artifact
(define-public (consecrate-artifact 
  (sentinel-id uint) 
  (artifact-essence (string-ascii 50)) 
  (divine-power uint)
)
  (let
    (
      (new-artifact-id (+ (var-get artifact-count) u1))
    )
    (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
    (asserts! (> divine-power u0) err-invalid-offering)
    (try! (validate-sacred-sentinel sentinel-id))
    
    (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
      sentinel-data
        (begin
          (asserts! (is-eq tx-sender (get shrine-keeper sentinel-data)) err-blessing-denied)
          
          (map-set protected-artifacts
            { artifact-id: new-artifact-id }
            {
              shrine-keeper: tx-sender,
              sentinel-id: sentinel-id,
              artifact-essence: artifact-essence,
              divine-power: divine-power,
              consecration-time: stacks-block-height,
              is-warded: false
            }
          )
          
          (var-set artifact-count new-artifact-id)
          
          (unwrap-panic (inscribe-ritual 
            "artifact-consecrated" 
            tx-sender 
            (some sentinel-id) 
            "Sacred artifact blessed for protection"
          ))
          
          (ok new-artifact-id)
        )
      err-artifact-missing
    )
  )
)

;; Toggle artifact ward protection
(define-public (toggle-artifact-ward (artifact-id uint))
  (match (map-get? protected-artifacts { artifact-id: artifact-id })
    artifact-data
      (let
        (
          (sentinel-id (get sentinel-id artifact-data))
        )
        (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
          sentinel-data
            (begin
              (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
              (asserts! 
                (or 
                  (is-eq tx-sender (get shrine-keeper artifact-data))
                  (is-eq tx-sender (get sentinel-spirit sentinel-data))
                ) 
                err-blessing-denied
              )
              
              (map-set protected-artifacts
                { artifact-id: artifact-id }
                (merge artifact-data { is-warded: (not (get is-warded artifact-data)) })
              )
              
              (unwrap-panic (inscribe-ritual 
                "artifact-ward-toggled" 
                tx-sender 
                (some sentinel-id) 
                "Artifact ward protection modified"
              ))
              
              (ok true)
            )
          err-artifact-missing
        )
      )
    err-artifact-missing
  )
)

;; Bestow blessing upon sentinel
(define-public (bestow-blessing 
  (sentinel-id uint) 
  (blessing-type (string-ascii 20))
)
  (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
    sentinel-data
      (begin
        (asserts! (is-eq tx-sender (get shrine-keeper sentinel-data)) err-blessing-denied)
        (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
        
        (map-set sentinel-blessings
          { sentinel-id: sentinel-id, blessing-type: blessing-type }
          { bestowed: true, blessed-at: stacks-block-height }
        )
        
        (unwrap-panic (inscribe-ritual 
          "blessing-bestowed" 
          tx-sender 
          (some sentinel-id) 
          "Divine blessing granted to sentinel"
        ))
        
        (ok true)
      )
    err-artifact-missing
  )
)

;; Withdraw blessing from sentinel
(define-public (withdraw-blessing 
  (sentinel-id uint) 
  (blessing-type (string-ascii 20))
)
  (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
    sentinel-data
      (begin
        (asserts! (is-eq tx-sender (get shrine-keeper sentinel-data)) err-blessing-denied)
        (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
        
        (map-set sentinel-blessings
          { sentinel-id: sentinel-id, blessing-type: blessing-type }
          { bestowed: false, blessed-at: stacks-block-height }
        )
        
        (unwrap-panic (inscribe-ritual 
          "blessing-withdrawn" 
          tx-sender 
          (some sentinel-id) 
          "Divine blessing withdrawn from sentinel"
        ))
        
        (ok true)
      )
    err-artifact-missing
  )
)

;; Register sacred witness
(define-public (register-sacred-witness 
  (witness-id uint) 
  (witness-spirit principal) 
  (witness-domain (string-ascii 20))
)
  (begin
    (asserts! (not (var-get sanctuary-sealed)) err-blessing-denied)
    
    (map-set sacred-witnesses
      { shrine-keeper: tx-sender, witness-id: witness-id }
      { witness-spirit: witness-spirit, witness-domain: witness-domain }
    )
    
    (unwrap-panic (inscribe-ritual 
      "witness-registered" 
      tx-sender 
      none 
      "Sacred witness has been registered"
    ))
    
    (ok true)
  )
)

;; Invoke apocalypse mode (oracle only)
(define-public (invoke-apocalypse-mode)
  (begin
    (asserts! (is-eq tx-sender sanctuary-oracle) err-oracle-only)
    (var-set apocalypse-mode true)
    
    (unwrap-panic (inscribe-ritual 
      "apocalypse-invoked" 
      tx-sender 
      none 
      "The end times have been invoked"
    ))
    
    (ok true)
  )
)

;; Restore from apocalypse mode (oracle only)
(define-public (restore-from-apocalypse)
  (begin
    (asserts! (is-eq tx-sender sanctuary-oracle) err-oracle-only)
    (asserts! (var-get apocalypse-mode) err-artifact-missing)
    (var-set apocalypse-mode false)
    
    (unwrap-panic (inscribe-ritual 
      "apocalypse-restored" 
      tx-sender 
      none 
      "Sanctuary restored from end times"
    ))
    
    (ok true)
  )
)

;; Toggle sanctuary seal (oracle only)
(define-public (toggle-sanctuary-seal)
  (begin
    (asserts! (is-eq tx-sender sanctuary-oracle) err-oracle-only)
    (var-set sanctuary-sealed (not (var-get sanctuary-sealed)))
    
    (unwrap-panic (inscribe-ritual 
      "sanctuary-seal-toggled" 
      tx-sender 
      none 
      "Sanctuary seal status has changed"
    ))
    
    (ok true)
  )
)

;; Update ritual cooldown (oracle only)
(define-public (update-ritual-cooldown (new-cooldown uint))
  (begin
    (asserts! (is-eq tx-sender sanctuary-oracle) err-oracle-only)
    (asserts! (> new-cooldown u0) err-invalid-offering)
    (var-set ritual-cooldown new-cooldown)
    
    (unwrap-panic (inscribe-ritual 
      "ritual-cooldown-updated" 
      tx-sender 
      none 
      "Sacred ritual cooldown period updated"
    ))
    
    (ok true)
  )
)

;; Sentinel vigil - maintains sentinel's awakened state
(define-public (sentinel-vigil (sentinel-id uint))
  (match (map-get? sacred-sentinels { sentinel-id: sentinel-id })
    sentinel-data
      (begin
        (asserts! (is-eq tx-sender (get sentinel-spirit sentinel-data)) err-blessing-denied)
        (asserts! (get is-awakened sentinel-data) err-sentinel-dormant)
        
        (map-set sacred-sentinels
          { sentinel-id: sentinel-id }
          (merge sentinel-data { last-vigil: stacks-block-height })
        )
        
        (ok true)
      )
    err-artifact-missing
  )
)