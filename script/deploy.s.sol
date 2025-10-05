// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {FakeLottery} from "../src/FakeLottery.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";

/*
    forge script script/deploy.s.sol --rpc-url <RPC_URL> --broadcast --verify -vvvv
    Running this script directly the implementation contract (FakeLottery.sol) will be deployed and then the proxy contract.
    The proxy address will be printed in the console. This is the address to interact with.
 */

 //! PROXY Version deployed: https://sepolia.etherscan.io/address/0xb41d24d7ec99c2d212aeb6c2be76be883458d6f0#code
 //! IMPLEMENTATION Version deployed: https://sepolia.etherscan.io/address/0x57ed0effa33b3bd83332be6435914fb66e90b618#code
 
contract FakeLotteryScript is Script {
    FakeLottery public fakeLottery;

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        address proxy = Upgrades.deployUUPSProxy("FakeLottery.sol", abi.encodeCall(fakeLottery.initialize, (45)));
        console.log("FakeLottery deployed at:", proxy);
        vm.stopBroadcast();
    }
}
