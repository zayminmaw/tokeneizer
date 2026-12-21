// SPDX-License-Identifier: MIT
pragma solidity ^0.8.39;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract Forteetwo42 is ERC20 {
    constructor() ERC20("Forteetwo42", "FT42") {
        _mint(msg.sender, 1000000 * 10 ** decimals());
    }
}