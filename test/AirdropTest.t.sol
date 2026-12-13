//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {Faucet} from "../src/Faucet.sol";
import {Airdrop} from "../src/Airdrop.sol";
import {DeployFaucet} from "../script/DeployFaucet.s.sol";

contract AirdropTest is Test {
    OurToken public ourToken;
    DeployFaucet public deployer;
    Faucet public faucet;
    Airdrop public airdrop;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address charlie = makeAddr("charlie");
    address david = makeAddr("david");

    function setUp() external {
        deployer = new DeployFaucet();
        (ourToken, faucet) = deployer.run();
        airdrop = new Airdrop();
    }

    function testAliceAirdropsFaucetToken() public {
        address[] memory recipients = new address[](3);
        recipients[0] = bob;
        recipients[1] = charlie;
        recipients[2] = david;

        uint256[] memory amounts = new uint256[](3);

        amounts[0] = 20;
        amounts[1] = 30;
        amounts[2] = 50;

        vm.startPrank(alice);

        faucet.requestToken();
        ourToken.approve(address(airdrop), faucet.amountAllowed());
        airdrop.multiTransferToken(address(ourToken), recipients, amounts);

        vm.stopPrank();

        assertEq(ourToken.balanceOf(alice), 0);
        assertEq(ourToken.balanceOf(address(faucet)), deployer.FAUCET_AMOUNT() - faucet.amountAllowed());
        assertEq(ourToken.allowance(alice, address(airdrop)), 0);

        for (uint256 i = 0; i < recipients.length; i++) {
            assertEq(ourToken.balanceOf(recipients[i]), amounts[i]);
        }
    }
}
