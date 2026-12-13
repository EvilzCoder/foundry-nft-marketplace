//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {Faucet} from "../src/Faucet.sol";
import {DeployFaucet} from "../script/DeployFaucet.s.sol";

contract FaucetTest is Test {
    OurToken public ourToken;
    Faucet public faucet;
    DeployFaucet public deployer;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        deployer = new DeployFaucet();
        (ourToken, faucet) = deployer.run();
    }

    function testFaucetStartsFunded() public view {
        assertEq(ourToken.balanceOf(address(faucet)), deployer.FAUCET_AMOUNT());
    }

    function testUserCanRequestToken() public {
        uint256 amount = faucet.amountAllowed();
        uint256 faucetBalanceBefore = ourToken.balanceOf(address(faucet));
        vm.prank(alice);
        faucet.requestToken();

        assertEq(ourToken.balanceOf(alice), amount);
        assertEq(ourToken.balanceOf(address(faucet)), faucetBalanceBefore - amount);
        assertTrue(faucet.requestedAddress(alice));
    }
}
