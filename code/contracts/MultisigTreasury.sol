// SPDX-License-Identifier: MIT
pragma solidity ^0.8.39;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title MultisigTreasury
/// @notice Holds FT42 and only sends it once enough signers have approved
contract MultisigTreasury {
    using SafeERC20 for IERC20;

    struct Proposal {
        address to;
        uint256 amount;
        uint256 approvals;
        bool executed;
    }

    /// @notice The token this treasury holds (FT42)
    IERC20 public immutable token;
    /// @notice Number of approvals needed to send tokens
    uint256 public immutable requiredApprovals;

    address[] private _signers;
    Proposal[] private _proposals;
    mapping(address account => bool) public isSigner;
    mapping(uint256 id => mapping(address signer => bool)) public hasApproved;

    event Proposed(uint256 indexed id, address indexed signer, address indexed to, uint256 amount);
    event Approved(uint256 indexed id, address indexed signer);
    event Revoked(uint256 indexed id, address indexed signer);
    event Executed(uint256 indexed id, address indexed signer);

    error NotSigner();
    error InvalidSetup();
    error InvalidRecipient();
    error UnknownProposal();
    error AlreadyExecuted();
    error AlreadyApproved();
    error NotApproved();
    error NotEnoughApprovals();

    modifier onlySigner() {
        if (!isSigner[msg.sender]) revert NotSigner();
        _;
    }

    /// @dev The proposal must exist and must not have been executed
    modifier onlyPending(uint256 id) {
        if (id >= _proposals.length) revert UnknownProposal();
        if (_proposals[id].executed) revert AlreadyExecuted();
        _;
    }

    /// @dev Signers and threshold are set once and can never change
    constructor(IERC20 token_, address[] memory signers_, uint256 requiredApprovals_) {
        if (address(token_).code.length == 0) revert InvalidSetup();
        if (requiredApprovals_ < 2 || requiredApprovals_ > signers_.length) revert InvalidSetup();

        for (uint256 i = 0; i < signers_.length; i++) {
            address signer = signers_[i];
            // A duplicate signer would make the threshold impossible to trust
            if (signer == address(0) || isSigner[signer]) revert InvalidSetup();
            isSigner[signer] = true;
        }

        token = token_;
        _signers = signers_;
        requiredApprovals = requiredApprovals_;
    }

    /// @notice Suggest a transfer. This also counts as the proposer's approval
    function propose(address to, uint256 amount) external onlySigner returns (uint256 id) {
        if (to == address(0)) revert InvalidRecipient();

        id = _proposals.length;
        _proposals.push(Proposal({to: to, amount: amount, approvals: 0, executed: false}));
        emit Proposed(id, msg.sender, to, amount);

        approve(id);
    }

    /// @notice Approve a pending proposal, once per signer
    function approve(uint256 id) public onlySigner onlyPending(id) {
        if (hasApproved[id][msg.sender]) revert AlreadyApproved();

        hasApproved[id][msg.sender] = true;
        _proposals[id].approvals++;
        emit Approved(id, msg.sender);
    }

    /// @notice Take back your approval before the proposal is executed
    function revoke(uint256 id) external onlySigner onlyPending(id) {
        if (!hasApproved[id][msg.sender]) revert NotApproved();

        hasApproved[id][msg.sender] = false;
        _proposals[id].approvals--;
        emit Revoked(id, msg.sender);
    }

    /// @notice Send the tokens once enough signers have approved
    function execute(uint256 id) external onlySigner onlyPending(id) {
        Proposal storage proposal = _proposals[id];
        if (proposal.approvals < requiredApprovals) revert NotEnoughApprovals();

        // Marked before the transfer so it can never be paid twice
        proposal.executed = true;
        emit Executed(id, msg.sender);

        token.safeTransfer(proposal.to, proposal.amount);
    }

    function getSigners() external view returns (address[] memory) {
        return _signers;
    }

    function getProposal(uint256 id) external view returns (Proposal memory) {
        if (id >= _proposals.length) revert UnknownProposal();
        return _proposals[id];
    }

    function proposalCount() external view returns (uint256) {
        return _proposals.length;
    }
}