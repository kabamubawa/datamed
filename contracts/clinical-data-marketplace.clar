;; DataMed - Decentralized Clinical Data Marketplace
;; A marketplace for buying and selling anonymized clinical research data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-invalid-license (err u106))
(define-constant err-access-expired (err u107))
(define-constant err-not-verified (err u108))
(define-constant err-invalid-params (err u109))
(define-constant err-transfer-failed (err u110))

;; Platform fee percentage (5%)
(define-constant platform-fee-percent u5)

;; Data category constants
(define-constant category-cardiology u1)
(define-constant category-oncology u2)
(define-constant category-neurology u3)
(define-constant category-radiology u4)
(define-constant category-genomics u5)
(define-constant category-clinical-trials u6)
(define-constant category-ehr u7)
(define-constant category-laboratory u8)
(define-constant category-imaging u9)

;; License type constants
(define-constant license-single-use u1)
(define-constant license-time-based u2)
(define-constant license-unlimited u3)

;; Data Variables
(define-data-var dataset-counter uint u0)
(define-data-var purchase-counter uint u0)
(define-data-var platform-earnings uint u0)

;; Data Maps

;; Provider registration and reputation
(define-map providers
    principal
    {
        name: (string-ascii 100),
        institution: (string-ascii 150),
        registration-block: uint,
        total-datasets: uint,
        total-sales: uint,
        reputation-score: uint,
        earnings: uint,
        is-active: bool
    }
)

;; Dataset listings
(define-map datasets
    uint
    {
        provider: principal,
        title: (string-ascii 200),
        description: (string-utf8 500),
        data-hash: (string-ascii 64),
        category: uint,
        sample-size: uint,
        price: uint,
        license-type: uint,
        license-duration-blocks: uint,
        is-verified: bool,
        is-active: bool,
        listed-block: uint,
        total-purchases: uint
    }
)

;; Purchase records and access rights
(define-map purchases
    uint
    {
        dataset-id: uint,
        buyer: principal,
        provider: principal,
        purchase-price: uint,
        purchase-block: uint,
        license-type: uint,
        expiry-block: uint,
        is-active: bool
    }
)

;; Access rights mapping (buyer + dataset-id -> purchase-id)
(define-map access-rights
    {buyer: principal, dataset-id: uint}
    uint
)

;; Dataset verification tracking
(define-map verifications
    uint
    {
        verified-by: principal,
        verified-block: uint,
        verification-notes: (string-utf8 300)
    }
)

;; Provider reputation tracking
(define-map provider-ratings
    {provider: principal, rater: principal, dataset-id: uint}
    {
        rating: uint,
        review: (string-utf8 200),
        review-block: uint
    }
)

;; Read-only functions

;; Get provider information
(define-read-only (get-provider (provider-address principal))
    (map-get? providers provider-address)
)

;; Get dataset information
(define-read-only (get-dataset (dataset-id uint))
    (map-get? datasets dataset-id)
)

;; Get purchase information
(define-read-only (get-purchase (purchase-id uint))
    (map-get? purchases purchase-id)
)

;; Check if buyer has access to dataset
(define-read-only (has-access (buyer principal) (dataset-id uint))
    (match (map-get? access-rights {buyer: buyer, dataset-id: dataset-id})
        purchase-id (match (map-get? purchases purchase-id)
            purchase (and 
                (get is-active purchase)
                (or 
                    (is-eq (get license-type purchase) license-unlimited)
                    (< stacks-block-height (get expiry-block purchase))
                )
            )
            false
        )
        false
    )
)

;; Get verification info for dataset
(define-read-only (get-verification (dataset-id uint))
    (map-get? verifications dataset-id)
)

;; Get total datasets count
(define-read-only (get-total-datasets)
    (var-get dataset-counter)
)

;; Get total purchases count
(define-read-only (get-total-purchases)
    (var-get purchase-counter)
)

;; Get platform earnings
(define-read-only (get-platform-earnings)
    (var-get platform-earnings)
)

;; Get provider rating
(define-read-only (get-rating (provider-address principal) (rater principal) (dataset-id uint))
    (map-get? provider-ratings {provider: provider-address, rater: rater, dataset-id: dataset-id})
)

;; Public functions

;; Register as a data provider
(define-public (register-provider (name (string-ascii 100)) (institution (string-ascii 150)))
    (let
        (
            (provider-address tx-sender)
        )
        (asserts! (is-none (map-get? providers provider-address)) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> (len institution) u0) err-invalid-params)
        
        (ok (map-set providers provider-address {
            name: name,
            institution: institution,
            registration-block: stacks-block-height,
            total-datasets: u0,
            total-sales: u0,
            reputation-score: u100,
            earnings: u0,
            is-active: true
        }))
    )
)

;; List a new dataset
(define-public (list-dataset 
    (title (string-ascii 200))
    (description (string-utf8 500))
    (data-hash (string-ascii 64))
    (category uint)
    (sample-size uint)
    (price uint)
    (license-type uint)
    (license-duration-blocks uint)
)
    (let
        (
            (dataset-id (+ (var-get dataset-counter) u1))
            (provider-address tx-sender)
            (provider-info (unwrap! (map-get? providers provider-address) err-unauthorized))
        )
        (asserts! (get is-active provider-info) err-unauthorized)
        (asserts! (> price u0) err-invalid-price)
        (asserts! (> (len title) u0) err-invalid-params)
        (asserts! (> (len data-hash) u0) err-invalid-params)
        (asserts! (<= category category-imaging) err-invalid-params)
        (asserts! (>= license-type license-single-use) err-invalid-license)
        (asserts! (<= license-type license-unlimited) err-invalid-license)
        
        (map-set datasets dataset-id {
            provider: provider-address,
            title: title,
            description: description,
            data-hash: data-hash,
            category: category,
            sample-size: sample-size,
            price: price,
            license-type: license-type,
            license-duration-blocks: license-duration-blocks,
            is-verified: false,
            is-active: true,
            listed-block: stacks-block-height,
            total-purchases: u0
        })
        
        (map-set providers provider-address 
            (merge provider-info {total-datasets: (+ (get total-datasets provider-info) u1)})
        )
        
        (var-set dataset-counter dataset-id)
        (ok dataset-id)
    )
)

;; Purchase dataset access
(define-public (purchase-dataset-access (dataset-id uint))
    (let
        (
            (buyer-address tx-sender)
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
            (provider-address (get provider dataset-info))
            (provider-info (unwrap! (map-get? providers provider-address) err-not-found))
            (purchase-price (get price dataset-info))
            (platform-fee (/ (* purchase-price platform-fee-percent) u100))
            (provider-payment (- purchase-price platform-fee))
            (purchase-id (+ (var-get purchase-counter) u1))
            (expiry-block (if (is-eq (get license-type dataset-info) license-time-based)
                (+ stacks-block-height (get license-duration-blocks dataset-info))
                u0
            ))
        )
        (asserts! (get is-active dataset-info) err-not-found)
        (asserts! (is-none (map-get? access-rights {buyer: buyer-address, dataset-id: dataset-id})) err-already-exists)
        
        ;; Transfer payment from buyer to provider
        (unwrap! (stx-transfer? provider-payment buyer-address provider-address) err-transfer-failed)
        
        ;; Transfer platform fee to contract
        (unwrap! (stx-transfer? platform-fee buyer-address contract-owner) err-transfer-failed)
        
        ;; Record purchase
        (map-set purchases purchase-id {
            dataset-id: dataset-id,
            buyer: buyer-address,
            provider: provider-address,
            purchase-price: purchase-price,
            purchase-block: stacks-block-height,
            license-type: (get license-type dataset-info),
            expiry-block: expiry-block,
            is-active: true
        })
        
        ;; Grant access rights
        (map-set access-rights {buyer: buyer-address, dataset-id: dataset-id} purchase-id)
        
        ;; Update dataset stats
        (map-set datasets dataset-id 
            (merge dataset-info {total-purchases: (+ (get total-purchases dataset-info) u1)})
        )
        
        ;; Update provider stats and earnings
        (map-set providers provider-address 
            (merge provider-info {
                total-sales: (+ (get total-sales provider-info) u1),
                earnings: (+ (get earnings provider-info) provider-payment)
            })
        )
        
        ;; Update platform earnings
        (var-set platform-earnings (+ (var-get platform-earnings) platform-fee))
        (var-set purchase-counter purchase-id)
        
        (ok purchase-id)
    )
)

;; Verify dataset (contract owner only)
(define-public (verify-dataset (dataset-id uint) (notes (string-utf8 300)))
    (let
        (
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (get is-active dataset-info) err-not-found)
        
        (map-set datasets dataset-id (merge dataset-info {is-verified: true}))
        (map-set verifications dataset-id {
            verified-by: tx-sender,
            verified-block: stacks-block-height,
            verification-notes: notes
        })
        
        (ok true)
    )
)

;; Update dataset price
(define-public (update-dataset-price (dataset-id uint) (new-price uint))
    (let
        (
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get provider dataset-info)) err-unauthorized)
        (asserts! (> new-price u0) err-invalid-price)
        
        (ok (map-set datasets dataset-id (merge dataset-info {price: new-price})))
    )
)

;; Deactivate dataset
(define-public (deactivate-dataset (dataset-id uint))
    (let
        (
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get provider dataset-info)) err-unauthorized)
        
        (ok (map-set datasets dataset-id (merge dataset-info {is-active: false})))
    )
)

;; Reactivate dataset
(define-public (reactivate-dataset (dataset-id uint))
    (let
        (
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get provider dataset-info)) err-unauthorized)
        
        (ok (map-set datasets dataset-id (merge dataset-info {is-active: true})))
    )
)

;; Withdraw earnings
(define-public (withdraw-earnings (amount uint))
    (let
        (
            (provider-address tx-sender)
            (provider-info (unwrap! (map-get? providers provider-address) err-not-found))
            (available-earnings (get earnings provider-info))
        )
        (asserts! (>= available-earnings amount) err-insufficient-funds)
        (asserts! (> amount u0) err-invalid-params)
        
        (unwrap! (as-contract (stx-transfer? amount tx-sender provider-address)) err-transfer-failed)
        
        (ok (map-set providers provider-address 
            (merge provider-info {earnings: (- available-earnings amount)})
        ))
    )
)

;; Rate provider
(define-public (rate-provider (provider-address principal) (dataset-id uint) (rating uint) (review (string-utf8 200)))
    (let
        (
            (rater-address tx-sender)
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
            (provider-info (unwrap! (map-get? providers provider-address) err-not-found))
        )
        (asserts! (is-eq provider-address (get provider dataset-info)) err-invalid-params)
        (asserts! (has-access rater-address dataset-id) err-unauthorized)
        (asserts! (<= rating u5) err-invalid-params)
        (asserts! (>= rating u1) err-invalid-params)
        
        (ok (map-set provider-ratings 
            {provider: provider-address, rater: rater-address, dataset-id: dataset-id}
            {
                rating: rating,
                review: review,
                review-block: stacks-block-height
            }
        ))
    )
)

;; Extend time-based license
(define-public (extend-license (dataset-id uint) (additional-blocks uint))
    (let
        (
            (buyer-address tx-sender)
            (access-purchase-id (unwrap! (map-get? access-rights {buyer: buyer-address, dataset-id: dataset-id}) err-not-found))
            (purchase-info (unwrap! (map-get? purchases access-purchase-id) err-not-found))
            (dataset-info (unwrap! (map-get? datasets dataset-id) err-not-found))
            (extension-price (/ (* (get price dataset-info) additional-blocks) (get license-duration-blocks dataset-info)))
            (platform-fee (/ (* extension-price platform-fee-percent) u100))
            (provider-payment (- extension-price platform-fee))
            (provider-address (get provider purchase-info))
            (provider-info (unwrap! (map-get? providers provider-address) err-not-found))
        )
        (asserts! (is-eq (get license-type purchase-info) license-time-based) err-invalid-license)
        (asserts! (get is-active purchase-info) err-not-found)
        
        (unwrap! (stx-transfer? provider-payment buyer-address provider-address) err-transfer-failed)
        (unwrap! (stx-transfer? platform-fee buyer-address contract-owner) err-transfer-failed)
        
        (map-set purchases access-purchase-id 
            (merge purchase-info {expiry-block: (+ (get expiry-block purchase-info) additional-blocks)})
        )
        
        (map-set providers provider-address 
            (merge provider-info {earnings: (+ (get earnings provider-info) provider-payment)})
        )
        
        (var-set platform-earnings (+ (var-get platform-earnings) platform-fee))
        
        (ok true)
    )
)

;; Update provider profile
(define-public (update-provider-profile (name (string-ascii 100)) (institution (string-ascii 150)))
    (let
        (
            (provider-address tx-sender)
            (provider-info (unwrap! (map-get? providers provider-address) err-not-found))
        )
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> (len institution) u0) err-invalid-params)
        
        (ok (map-set providers provider-address 
            (merge provider-info {name: name, institution: institution})
        ))
    )
)

