//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Airdrop {
    function getSum(uint256[] calldata amounts) public pure returns (uint256 total) {
        for (uint256 i = 0; i < amounts.length; i++) {
            total += amounts[i];
        }

        return total;
    }

    function multiTransferToken(address tokenAddress, address[] calldata recipients, uint256[] calldata amounts)
        external
    {
        require(recipients.length == amounts.length, "Lengths mismatch");

        IERC20 token = IERC20(tokenAddress);
        uint256 total = getSum(amounts);

        require(token.allowance(msg.sender, address(this)) >= total, "Insufficient allowance");

        for (uint256 i = 0; i < recipients.length; i++) {
            require(token.transferFrom(msg.sender, recipients[i], amounts[i]), "Transfer failed");
        }
    }
}
