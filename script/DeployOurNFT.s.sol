//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {OurNFT} from "../src/OurNFT.sol";
import {Faucet} from "../src/Faucet.sol";

contract DeployOurNFT is Script {
    function run(
        address faucetAddress,
        address treasury
    ) external returns (OurNFT nft) {
        address paymentToken = Faucet(faucetAddress).tokenContract();
        vm.startBroadcast();
        nft = new OurNFT(paymentToken, treasury);
        vm.stopBroadcast();
    }
}
