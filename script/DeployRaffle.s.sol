//SPDX License-Identifier: MIT
pragma solidity 0.8.34;
import {Script} from "forge-std/Script.sol";
import {Raffle} from "../src/Raffle.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {createsubscription, fundSubscription, Addconsumer} from "./interaction.s.sol";
contract DeployRaffle is Script {
    /* struct selectednetwork{
        uint256 ticketvalue;
        uint256 intervaltime;
        bytes32 gasslane;
        uint64 subscriptionId;
        uint32 callbackGasLimit;
        address vrfCoordinator;
   }*/
    function run() external returns (Raffle, HelperConfig) {
        HelperConfig helperconfig = new HelperConfig();
        (
            uint256 ticketvalue,
            uint256 intervaltime,
            bytes32 gasslane,
            uint64 subscriptionId,
            uint32 callbackGasLimit,
            address vrfCoordinator,
            address link
        ) = helperconfig.activenetwork();
        //selectednetwork memory activenetwork = helperconfig.activenetwork();
        if (subscriptionId == 0) {
            createsubscription createSub = new createsubscription();
            subscriptionId = createSub.createSubscription(vrfCoordinator);
        }
        fundSubscription fund = new fundSubscription();
        fund.fundSubscription(subscriptionId, vrfCoordinator, link);
        vm.startBroadcast();
        Raffle raffle = new Raffle(
            /*(activenetwork)*/ ticketvalue,
            intervaltime,
            gasslane,
            subscriptionId,
            callbackGasLimit,
            vrfCoordinator
        );
        vm.stopBroadcast();
        Addconsumer addconsumer = new Addconsumer();
        addconsumer.AddConsumer(
            address(raffle),
            subscriptionId,
            vrfCoordinator
        );
        return (raffle, helperconfig);
    }
}
