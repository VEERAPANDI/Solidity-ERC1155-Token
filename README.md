# 🧾 EvidenceVault

A secure, non-transferable digital evidence management smart contract built with **Solidity (v0.8.20)** using **OpenZeppelin v5**.

`EvidenceVault` enables case creation, evidence registration via file hashes, and cryptographic proof of integrity using ERC-1155 tokens that are permanently non-transferable.

---

## 🚀 Overview

EvidenceVault allows an authorized owner (e.g., law enforcement agency, legal authority, forensic department) to:

* Create digital cases
* Add evidence records (stored as file hashes)
* Seal cases permanently
* Mint non-transferable ERC-1155 tokens representing evidence

Each piece of evidence:

* Is linked to a specific case
* Stores a `bytes32` file hash (e.g., SHA-256)
* Is timestamped on-chain
* Is minted as a **soulbound-style ERC1155 token**
* Cannot be transferred once created

---

## 🏗 Built With

* Solidity `^0.8.20`
* OpenZeppelin Contracts v5
* ERC-1155 Multi Token Standard

---

## 📦 Contract Architecture

### Structs

```solidity
struct CaseInfo {
    bool exists;
    bool isSealed;
    uint256 createdAt;
}

struct EvidenceInfo {
    bytes32 fileHash;
    uint256 timestamp;
}
```

---

## 🔐 Security Design

### ✅ Ownership Control

Only the contract owner can:

* Create cases
* Add evidence
* Seal cases

Uses `Ownable` from OpenZeppelin v5.

---

### ✅ Non-Transferable Evidence Tokens

Evidence tokens are minted as ERC-1155 tokens but are **non-transferable**.

This is enforced by overriding `_update()`:

```solidity
if (from != address(0)) {
    revert("Evidence tokens are non-transferable");
}
```

✔ Minting allowed
❌ Transfers blocked
❌ Burns blocked

---

### ✅ Case Sealing

Once a case is sealed:

* No further evidence can be added
* Status is permanently locked

---

## 📚 Contract Functions

### Case Management

| Function                     | Description              |
| ---------------------------- | ------------------------ |
| `createCase(uint256 caseId)` | Creates a new case       |
| `sealCase(uint256 caseId)`   | Permanently seals a case |
| `getCase(uint256 caseId)`    | Returns case metadata    |

---

### Evidence Management

| Function                                                                 | Description                    |
| ------------------------------------------------------------------------ | ------------------------------ |
| `addEvidence(uint256 caseId, uint256 evidenceTokenId, bytes32 fileHash)` | Adds evidence to case          |
| `getEvidenceCount(uint256 caseId)`                                       | Returns total evidence count   |
| `getEvidence(uint256 caseId, uint256 index)`                             | Returns specific evidence info |

---

## 🧠 How It Works

1. Owner creates a case
2. Owner adds evidence using file hash
3. Contract:

   * Stores hash
   * Timestamps it
   * Mints a non-transferable ERC1155 token
4. Case can be sealed permanently

---

## 📌 Example Workflow

```text
createCase(1)
addEvidence(1, 1001, 0xabc123...)
addEvidence(1, 1002, 0xdef456...)
sealCase(1)
```

## ⚠️ Important Notes

* This contract does NOT store actual files — only file hashes.
* File integrity must be verified off-chain by recomputing the hash.
* Ensure strong key management for the owner account.

---

## 📄 License

MIT License

---

## 👨‍⚖️ Use Cases

* Digital forensics
* Law enforcement evidence tracking
* Legal document notarization
* Regulatory compliance archives
* Corporate investigation records