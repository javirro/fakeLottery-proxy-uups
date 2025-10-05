// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {FakeLotteryV2} from "../src/FakeLotteryV2.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";

/*
    forge script script/deploy.s.sol --rpc-url <RPC_URL> --broadcast --verify -vvvv
    Running this script directly the implementation contract (FakeLottery.sol) will be deployed and then the proxy contract.
    The proxy address will be printed in the console. This is the address to interact with.
 */
 
contract UpgradeUUPS is Script {

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        address uupsProxy = address(0xb41D24D7ec99C2D212AEb6c2Be76BE883458d6F0);
        Upgrades.upgradeProxy(uupsProxy,"FakeLotteryV2.sol",abi.encodeCall(FakeLotteryV2.initializeV2, ()));
        // address proxy = Upgrades.deployUUPSProxy("Store.sol", abi.encodeCall(store.initialize, (45)));
        vm.stopBroadcast();
    }
}
