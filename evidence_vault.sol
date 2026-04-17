// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract EvidenceVault is ERC1155, Ownable {

    /* =======================
            STRUCTS
    ======================= */

    struct CaseInfo {
        bool exists;
        bool isSealed;
        uint256 createdAt;
    }

    struct EvidenceInfo {
        bytes32 fileHash;
        uint256 timestamp;
    }

    /* =======================
            STORAGE
    ======================= */

    mapping(uint256 => CaseInfo) private cases;
    mapping(uint256 => EvidenceInfo[]) private evidences;

    /* =======================
            EVENTS
    ======================= */

    event CaseCreated(uint256 indexed caseId, uint256 createdAt);
    event EvidenceAdded(
        uint256 indexed caseId,
        uint256 indexed evidenceTokenId,
        bytes32 fileHash
    );
    event CaseSealed(uint256 indexed caseId);

    /* =======================
          CONSTRUCTOR
    ======================= */

    constructor()
        ERC1155("")
        Ownable(msg.sender)
    {}

    /* =======================
          CASE FUNCTIONS
    ======================= */

    function createCase(uint256 caseId) external onlyOwner {
        require(caseId != 0, "Invalid case ID");
        require(!cases[caseId].exists, "Case already exists");

        cases[caseId] = CaseInfo({
            exists: true,
            isSealed: false,
            createdAt: block.timestamp
        });

        emit CaseCreated(caseId, block.timestamp);
    }

    function sealCase(uint256 caseId) external onlyOwner {
        require(cases[caseId].exists, "Case not found");
        require(!cases[caseId].isSealed, "Case already sealed");

        cases[caseId].isSealed = true;
        emit CaseSealed(caseId);
    }

    /* =======================
        EVIDENCE FUNCTIONS
    ======================= */

    function addEvidence(
        uint256 caseId,
        uint256 evidenceTokenId,
        bytes32 fileHash
    ) external onlyOwner {
        require(cases[caseId].exists, "Case not found");
        require(!cases[caseId].isSealed, "Case is sealed");

        evidences[caseId].push(
            EvidenceInfo({
                fileHash: fileHash,
                timestamp: block.timestamp
            })
        );

        // Mint non-transferable ERC1155 token
        _mint(address(this), evidenceTokenId, 1, "");

        emit EvidenceAdded(caseId, evidenceTokenId, fileHash);
    }

    /* =======================
      TRANSFER RESTRICTION
      (OZ v5 way)
    ======================= */

    function _update(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory values
    ) internal override {
        // Allow only minting (from == address(0))
        if (from != address(0)) {
            revert("Evidence tokens are non-transferable");
        }

        super._update(from, to, ids, values);
    }

    /* =======================
            READ FUNCTIONS
    ======================= */

    function getCase(uint256 caseId) external view returns (CaseInfo memory) {
        require(cases[caseId].exists, "Case not found");
        return cases[caseId];
    }

    function getEvidenceCount(uint256 caseId) external view returns (uint256) {
        require(cases[caseId].exists, "Case not found");
        return evidences[caseId].length;
    }

    function getEvidence(
        uint256 caseId,
        uint256 index
    ) external view returns (EvidenceInfo memory) {
        require(cases[caseId].exists, "Case not found");
        require(index < evidences[caseId].length, "Invalid evidence index");
        return evidences[caseId][index];
    }
}