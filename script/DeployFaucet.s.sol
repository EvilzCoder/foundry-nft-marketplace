//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {OurToken} from "../src/OurToken.sol";
import {Faucet} from "../src/Faucet.sol";

contract DeployFaucet is Script {
    uint256 public constant INITIAL_SUPPLY = 10000;
    uint256 public constant FAUCET_AMOUNT = 1000;

    function run() external returns (OurToken, Faucet) {
        vm.startBroadcast();
        OurToken ourToken = new OurToken(INITIAL_SUPPLY);
        Faucet faucet = new Faucet(address(ourToken));
        require(ourToken.transfer(address(faucet), FAUCET_AMOUNT), "Funding failed!");
        vm.stopBroadcast();
        return (ourToken, faucet);
    }
}
