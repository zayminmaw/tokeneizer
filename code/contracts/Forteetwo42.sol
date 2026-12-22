// SPDX-License-Identifier: MIT
pragma solidity ^0.8.39;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title Forteetwo42 (FT42)
/// @notice Fixed-supply ERC-20 token with no owner and no public minting
contract Forteetwo42 is ERC20 {

    /// @dev Mints the whole supply once, to the deployer's wallet
    constructor() ERC20("Forteetwo42", "FT42") {
        _mint(msg.sender, 1000000 * 10 ** decimals());
    }
}