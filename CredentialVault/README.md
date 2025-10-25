# CredentialVault Smart Contract

A decentralized digital certification management system built on Stacks blockchain, secured by Bitcoin's consensus mechanism.

## Overview

CredentialVault provides a transparent, immutable credential verification solution that enables institutions, individuals, and organizations to issue, verify, and manage digital certifications. Every status change and transfer is permanently recorded on the blockchain, ensuring authenticity and preventing fraud throughout the credential lifecycle.

## Features

- **Credential Issuance**: Create verifiable digital certificates with cryptographic hashes
- **Status Management**: Track credentials through multiple verification stages (Issued, Validated, Suspended, Revoked)
- **Credential Transfer**: Securely transfer ownership between holders with complete audit trails
- **Verifier Trust Network**: Issuers can authorize trusted third-party verifiers
- **Complete Verification Log**: Every credential maintains a full chronological record of all verifications
- **Decentralized Trust**: All data is stored immutably on the Stacks blockchain

## Credential Status Flow

```
STATUS-ISSUED (0) → STATUS-VALIDATED (1) → STATUS-SUSPENDED (2) → STATUS-REVOKED (3)
```

## Core Functions

### Issue Credential
```clarity
(issue-credential (certificate-hash (string-ascii 100)) 
                  (institution-name (string-ascii 100)) 
                  (credential-type (string-ascii 100)))
```
Creates a new credential entry with a cryptographic hash and returns the unique credential ID.

### Update Status
```clarity
(update-credential-status (credential-id uint) 
                          (new-status uint) 
                          (entity (string-ascii 100)) 
                          (remarks (string-ascii 256)))
```
Updates a credential's verification status. Only the current holder or trusted verifiers can perform this action.

### Transfer Credential
```clarity
(transfer-credential (credential-id uint) 
                     (new-holder principal) 
                     (entity (string-ascii 100)) 
                     (remarks (string-ascii 256)))
```
Transfers credential ownership to a new holder and automatically sets status to SUSPENDED for review.

### Verifier Management
```clarity
(add-trusted-verifier (verifier principal))
(revoke-trusted-verifier (verifier principal))
```
Issuers can authorize or revoke trusted verifier permissions for their credentials.

## Read-Only Functions

- `get-credential`: Retrieve complete credential information
- `get-log`: Fetch specific verification log entry details
- `get-log-count`: Get total number of verification logs for a credential
- `is-verifier-trusted`: Check if a verifier is trusted by an issuer

## Data Structure

### Credential Record
- `certificate-hash`: Cryptographic hash of the original certificate
- `issuer`: Principal who issued the credential
- `current-holder`: Principal who currently owns the credential
- `status`: Current verification status (0-3)
- `issued-at`: Block height when credential was issued
- `updated-at`: Block height of last update
- `institution-name`: Name of issuing institution
- `credential-type`: Type of credential (degree, certificate, license, etc.)

### Verification Log
- `verifier`: Principal who performed the verification
- `status`: Status at time of verification
- `entity`: Organization or entity performing verification
- `timestamp`: Block height when verification occurred
- `remarks`: Additional context or notes

## Use Cases

- **Academic Credentials**: Universities issuing tamper-proof degrees and transcripts
- **Professional Certifications**: Industry bodies managing professional licenses
- **Employment Verification**: Companies validating work history and skills
- **Identity Documents**: Government-issued ID verification
- **Training Certificates**: Educational platforms certifying course completion
- **Background Checks**: Trusted verifiers validating credential authenticity

## Error Codes

- `u100`: Issuer-only operation attempted by non-issuer
- `u101`: Credential not found
- `u102`: Permission denied - unauthorized user
- `u103`: Credential already exists
- `u104`: Invalid status code provided

## Security Features

- Cryptographic hash verification for authenticity
- Permission verification for all state-changing operations
- Trust network system for multi-party verification
- Immutable audit trail of all credential changes
- Blockchain-secured data integrity

## Integration Examples

### For Educational Institutions
1. Issue credential with student's certificate hash
2. Add trusted verifiers (employers, other institutions)
3. Monitor verification logs for credential usage

### For Employers
1. Request credential verification from candidates
2. Validate credential status and authenticity
3. Log verification for compliance records

### For Credential Holders
1. Receive credential from issuer
2. Transfer to digital wallet or portfolio
3. Share credential ID for third-party verification
