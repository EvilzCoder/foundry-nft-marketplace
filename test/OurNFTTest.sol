// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {Faucet} from "../src/Faucet.sol";
import {OurNFT} from "../src/OurNFT.sol";
import {DeployFaucet} from "../script/DeployFaucet.s.sol";
import {DeployOurNFT} from "../script/DeployOurNFT.s.sol";

contract OurNFTTest is Test {
    OurToken public ourToken;
    Faucet public faucet;
    OurNFT public ourNFT;

    address alice = makeAddr("alice");
    address treasury = makeAddr("treasury");

    function setUp() public {
        (ourToken, faucet) = new DeployFaucet().run();

        ourNFT = new DeployOurNFT().run(address(faucet), treasury);
    }

    function testAliceMintsWithFaucetTokens() public {
        uint256 price = ourNFT.MINT_PRICE();

        vm.startPrank(alice);

        faucet.requestToken();
        ourToken.approve(address(ourNFT), price);
        ourNFT.mint();

        vm.stopPrank();

        assertEq(
            ourToken.balanceOf(alice),
            faucet.amountAllowed() - ourNFT.MINT_PRICE()
        );
        assertEq(ourToken.balanceOf(treasury), 50);
        assertEq(ourNFT.ownerOf(1), alice);
        assertEq(ourNFT.balanceOf(alice), 1);
    }
}
