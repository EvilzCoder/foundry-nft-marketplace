//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Faucet {
    uint256 public amountAllowed = 100;
    address public tokenContract;
    mapping(address => bool) public requestedAddress;

    event SendToken(address indexed receiver, uint256 indexed amount);

    constructor(address _tokenContract) {
        tokenContract = _tokenContract;
    }

    function requestToken() external {
        require(!requestedAddress[msg.sender], "Can't Request Multiple Times!");
        IERC20 token = IERC20(tokenContract);

        require(token.balanceOf(address(this)) >= amountAllowed, "Faucet Empty!");
        requestedAddress[msg.sender] = true;
        require(token.transfer(msg.sender, amountAllowed), "Transfer failed!");
        emit SendToken(msg.sender, amountAllowed);
    }
}
