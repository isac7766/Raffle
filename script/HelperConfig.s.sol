//SPDX License-Identifier: MIT
pragma solidity 0.8.34;
import {Script} from "forge-std/Script.sol";
import {VRFCoordinatorV2Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2Mock.sol";
Contract HelperConfic is Script {
    constructor(){
        if(block.chainid == 1115511){
            activenetwork = sepoliatestnetnetwork();
        }
        else{
            activenetwork == anvilnetwork();
        }
    }
   struct selectednetwork{
        uint256 ticketvalue;
        uint256 intervaltime;
        bytes32 gasslane;
        uint64 subscriptionId;
        uint32 callbackGasLimit;
        address vrfCoordinator;
        address link;
   }
   uint96 constant _baseFee = 0.1 ether;
   uint96 constant _gasPriceLink = 1e18;
   selectednetwork public activenetwork;
   function sepoliatestnetnetwork() external pure returns (selectednetwork memory){
    selectednetwork memory s_network = selectednetwork({ticketvalue:/* */,
    intervaltime:/* */,
    gasslane:,subscriptionId:/* */,
    callbackGasLimit:/* */,
    vrfCoordinator:/* */,
    link:/* */});
    return s_network;
   }
   function anvilnetwork()external returns(selectednetwork memory){
    if (activenetwork.vrfCoordinator != address(0)){
        return activenetwork;
    }
    vm.startBroadcast();
    VRFCoordinatorV2Mock Mocks = new VRFCoordinatorV2Mock(_baseFee,_gasPriceLink);
    vm.stopBroadcast();
    //we need to deploy link contract
    selectednetwork memory a_network = selectednetwork({ticketvalue:/* */,
    intervaltime:/* */,
    gasslane:,subscriptionId:/* */,
    callbackGasLimit:/* */,
    vrfCoordinator:addres(Mocks),
    link:address(Link)});
    return s_network;
   }
   
   
   
   
   
   
   
   
    function run() external {
        vm.startBroadcast();
        // Helper configuration logic here
        vm.stopBroadcast();
    }
}