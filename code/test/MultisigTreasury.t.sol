// SPDX-License-Identifier: MIT
pragma solidity ^0.8.39;

import {Forteetwo42} from "../contracts/Forteetwo42.sol";
import {MultisigTreasury} from "../contracts/MultisigTreasury.sol";

/// @dev Test-only helpers built into Hardhat's test runner
interface Vm {
    /// @dev Makes the next call come from `sender`
    function prank(address sender) external;
    /// @dev The next call must fail with this error
    function expectRevert(bytes4 errorSelector) external;
    /// @dev The next call must fail, with any error
    function expectRevert() external;
}

contract MultisigTreasuryTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    address private constant ALICE = address(0xA11CE);
    address private constant BOB = address(0xB0B);
    address private constant CAROL = address(0xCA401);
    address private constant OUTSIDER = address(0xBAD);
    address private constant RECIPIENT = address(0xBEEF);

    uint256 private constant FUNDS = 100 * 10 ** 18;
    uint256 private constant PAYMENT = 40 * 10 ** 18;

    Forteetwo42 private token;
    MultisigTreasury private treasury;

    /// @dev Runs before every test: a new 2-of-3 treasury holding 100 FT42
    function setUp() public {
        token = new Forteetwo42();
        treasury = new MultisigTreasury(token, _signers(ALICE, BOB, CAROL), 2);
        token.transfer(address(treasury), FUNDS);
    }

    // --- Normal use ---

    function testProposeCountsAsFirstApproval() public {
        _propose(PAYMENT);

        require(treasury.getProposal(0).approvals == 1, "Incorrect approvals");
        require(treasury.hasApproved(0, ALICE), "Proposer did not approve");
    }

    function testTwoApprovalsSendTokens() public {
        _propose(PAYMENT);
        _approve(BOB);
        _execute(BOB);

        require(token.balanceOf(RECIPIENT) == PAYMENT, "Recipient not paid");
        require(token.balanceOf(address(treasury)) == FUNDS - PAYMENT, "Incorrect treasury balance");
        require(treasury.getProposal(0).executed, "Not marked as executed");
    }

    // --- Attacks and mistakes ---

    function testOneApprovalIsNotEnough() public {
        _propose(PAYMENT);

        vm.expectRevert(MultisigTreasury.NotEnoughApprovals.selector);
        _execute(ALICE);
    }

    function testSignerCannotApproveTwice() public {
        _propose(PAYMENT);

        vm.expectRevert(MultisigTreasury.AlreadyApproved.selector);
        _approve(ALICE);
    }

    function testOutsiderCannotPropose() public {
        vm.expectRevert(MultisigTreasury.NotSigner.selector);
        vm.prank(OUTSIDER);
        treasury.propose(OUTSIDER, FUNDS);
    }

    function testOutsiderCannotApprove() public {
        _propose(PAYMENT);

        vm.expectRevert(MultisigTreasury.NotSigner.selector);
        _approve(OUTSIDER);
    }

    function testOutsiderCannotExecute() public {
        _propose(PAYMENT);
        _approve(BOB);

        vm.expectRevert(MultisigTreasury.NotSigner.selector);
        _execute(OUTSIDER);
    }

    function testRevokedApprovalDoesNotCount() public {
        _propose(PAYMENT);
        _approve(BOB);

        vm.prank(ALICE);
        treasury.revoke(0);

        vm.expectRevert(MultisigTreasury.NotEnoughApprovals.selector);
        _execute(CAROL);
    }

    function testCannotExecuteTwice() public {
        _propose(PAYMENT);
        _approve(BOB);
        _execute(BOB);

        vm.expectRevert(MultisigTreasury.AlreadyExecuted.selector);
        _execute(BOB);
    }

    function testCannotApproveUnknownProposal() public {
        vm.expectRevert(MultisigTreasury.UnknownProposal.selector);
        _approve(ALICE);
    }

    /// @dev A failed transfer undoes everything, so it can be retried later
    function testUnderfundedTransferCanBeRetried() public {
        _propose(FUNDS + 1);
        _approve(BOB);

        vm.expectRevert();
        _execute(BOB);
        require(!treasury.getProposal(0).executed, "Should still be pending");

        token.transfer(address(treasury), 1);
        _execute(BOB);
        require(token.balanceOf(RECIPIENT) == FUNDS + 1, "Retry failed");
    }

    // --- Constructor ---

    function testRejectsDuplicateSigners() public {
        vm.expectRevert(MultisigTreasury.InvalidSetup.selector);
        new MultisigTreasury(token, _signers(ALICE, ALICE, BOB), 2);
    }

    function testRejectsThresholdOfOne() public {
        vm.expectRevert(MultisigTreasury.InvalidSetup.selector);
        new MultisigTreasury(token, _signers(ALICE, BOB, CAROL), 1);
    }

    function testRejectsThresholdAboveSignerCount() public {
        vm.expectRevert(MultisigTreasury.InvalidSetup.selector);
        new MultisigTreasury(token, _signers(ALICE, BOB, CAROL), 4);
    }

    // --- Helpers ---

    /// @dev Alice proposes paying RECIPIENT. In each test this is proposal 0
    function _propose(uint256 amount) private {
        vm.prank(ALICE);
        treasury.propose(RECIPIENT, amount);
    }

    function _approve(address signer) private {
        vm.prank(signer);
        treasury.approve(0);
    }

    function _execute(address signer) private {
        vm.prank(signer);
        treasury.execute(0);
    }

    function _signers(address a, address b, address c) private pure returns (address[] memory list) {
        list = new address[](3);
        list[0] = a;
        list[1] = b;
        list[2] = c;
    }
}