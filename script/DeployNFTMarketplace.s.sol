//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {NFTMarketplace} from "../src/NFTMarketplace.sol";
import {Faucet} from "../src/Faucet.sol";

contract DeployNFTMarketplace is Script {
    address public paymentToken;

    function run(
        address faucetAddress
    ) external returns (NFTMarketplace nftMarketplace) {
        paymentToken = Faucet(faucetAddress).tokenContract();
        vm.startBroadcast();
        nftMarketplace = new NFTMarketplace(paymentToken);
        vm.stopBroadcast();
    }
}
