//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {OurToken} from "../src/OurToken.sol";
import {Faucet} from "../src/Faucet.sol";
import {OurNFT} from "../src/OurNFT.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";

import {DeployFaucet} from "../script/DeployFaucet.s.sol";
import {DeployOurNFT} from "../script/DeployOurNFT.s.sol";
import {DeployNFTMarketplace} from "../script/DeployNFTMarketplace.s.sol";

contract NFTMarketplaceTest is Test {
    OurToken public ourToken;
    Faucet public faucet;
    OurNFT public ourNFT;
    NFTMarketplace public nftMarketplace;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address treasury = makeAddr("treasury");

    function setUp() external {
        (ourToken, faucet) = new DeployFaucet().run();

        ourNFT = new DeployOurNFT().run(address(faucet), address(treasury));

        DeployNFTMarketplace deployer = new DeployNFTMarketplace();
        nftMarketplace = deployer.run(address(faucet));
    }

    function _mintAndListAlice(uint256 tokenId, uint256 price) internal {
        vm.startPrank(alice);

        faucet.requestToken();
        ourToken.approve(address(ourNFT), ourNFT.MINT_PRICE());
        ourNFT.mint();

        ourNFT.approve(address(nftMarketplace), tokenId);
        nftMarketplace.listItem(address(ourNFT), tokenId, price);
        vm.stopPrank();
    }

    function testBobBuysAliceNFT() public {
        uint256 tokenId = 1;
        uint256 price = 80;

        // Alice
        _mintAndListAlice(tokenId, price);
        assertEq(ourNFT.ownerOf(tokenId), address(alice));

        // Bob

        vm.startPrank(bob);

        faucet.requestToken();
        ourToken.approve(address(nftMarketplace), price);
        nftMarketplace.buyItem(address(ourNFT), tokenId, price);
        vm.stopPrank();

        assertEq(ourNFT.ownerOf(tokenId), address(bob));
        assertEq(ourToken.balanceOf(alice), 130);
        assertEq(ourToken.balanceOf(bob), 20);
        assertEq(ourToken.balanceOf(treasury), 50);

        NFTMarketplace.Listing memory listing = nftMarketplace.getListing(
            address(ourNFT),
            tokenId
        );

        assertEq(listing.seller, address(0));
        assertEq(listing.price, 0);
    }
}
