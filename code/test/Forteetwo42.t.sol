
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.39;

import {Forteetwo42} from "../contracts/Forteetwo42.sol";

/// @dev Separate account that spends tokens using an allowance
contract TokenSpender {
    function spend(
        Forteetwo42 token,
        address from,
        address to,
        uint256 amount
    ) external {
        token.transferFrom(from, to, amount);
    }
}

contract Forteetwo42Test {
    function testTokenName() public {
        Forteetwo42 token = new Forteetwo42();
        require(
            keccak256(bytes(token.name())) ==
            keccak256(bytes("Forteetwo42")),
            "Incorrect token name"
        );
    }

    function testTokenSymbol() public {
        Forteetwo42 token = new Forteetwo42();
        require(
            keccak256(bytes(token.symbol())) ==
            keccak256(bytes("FT42")),
            "Incorrect token symbol"
        );
    }

    function testInitialSupply() public {
        Forteetwo42 token = new Forteetwo42();
        require(
            token.totalSupply() == 1_000_000 * 10 ** 18,
            "Incorrect total supply"
        );
    }

    function testDeployerReceivesSupply() public {
        Forteetwo42 token = new Forteetwo42();
        require(
            token.balanceOf(address(this)) == 1_000_000 * 10 ** 18,
            "Incorrect deployer balance"
        );
    }

    function testTransfer() public {
        Forteetwo42 token = new Forteetwo42();

        address recipient = address(0xBEEF);
        uint256 amount = 100 * 10 ** 18;

        token.transfer(recipient, amount);

        require(
            token.balanceOf(recipient) == amount,
            "Incorrect recipient balance"
        );
    }

    function testSupplyRemainsFixedAfterTransfer() public {
        Forteetwo42 token = new Forteetwo42();

        token.transfer(address(0xBEEF), 100 * 10 ** 18);

        require(
            token.totalSupply() == 1_000_000 * 10 ** 18,
            "Supply changed"
        );
    }

    function testTransferMoreThanBalance() public {
        Forteetwo42 token = new Forteetwo42();

        address recipient = address(0xBEEF);

        (bool success, ) = address(token).call(
            abi.encodeWithSignature(
                "transfer(address,uint256)",
                recipient,
                1_000_001 * 10 ** 18
            )
        );

        require(!success, "Transfer should have reverted");
    }

    function testApproveAndTransferFrom() public {
        Forteetwo42 token = new Forteetwo42();
        TokenSpender spender = new TokenSpender();

        address recipient = address(0xCAFE);
        uint256 allowanceAmount = 100 * 10 ** 18;
        uint256 spentAmount = 40 * 10 ** 18;

        token.approve(address(spender), allowanceAmount);

        require(
            token.allowance(address(this), address(spender)) == allowanceAmount,
            "Incorrect allowance"
        );

        spender.spend(token, address(this), recipient, spentAmount);

        require(
            token.balanceOf(recipient) == spentAmount,
            "Incorrect recipient balance"
        );
        require(
            token.balanceOf(address(this)) == token.totalSupply() - spentAmount,
            "Incorrect owner balance"
        );
        require(
            token.allowance(address(this), address(spender)) ==
            allowanceAmount - spentAmount,
            "Allowance was not reduced"
        );
    }

    function testTransferFromWithoutApproval() public {
        Forteetwo42 token = new Forteetwo42();
        TokenSpender spender = new TokenSpender();

        (bool success, ) = address(spender).call(
            abi.encodeCall(
                TokenSpender.spend,
                (token, address(this), address(0xCAFE), 100 * 10 ** 18)
            )
        );

        require(!success, "Unauthorized spender transferred tokens");
    }
}
