//SPDX License Identifier:MIT
pragma solidity 0.8.34;
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {VRFCoordinatorV2Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2Mock.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol"; //we need to install foundry-devops package to use this
contract createsubscription is Script {
    function createSubscriptionUsingConfig() public returns (uint64) {
        HelperConfig helperconfig = new HelperConfig();
        (, , , , , address vrfCoordinator) = helperconfig.activenetwork();
        return createSubscription(vrfCoordinator);
    }

    function createSubscription(
        address vrfCoordinator
    ) public returns (uint64) {
        console.log("Creating subscription on ChainId: ", block.chainid);
        vm.startBroadcast();
        uint64 subId = VRFCoordinatorV2Mock(vrfCoordinator)
            .createSubscription();
        vm.stopBroadcast();
        console.log("Your sub Id is: ", subId);
        console.log("Please update subscriptionId in HelperConfig.s.sol");
        return subId;
    }
    function run() external returns (uint64) {
        return createSubscriptionUsingConfig();
    }
    /*function run() external returns (uint64) {
        HelperConfig helperconfig = new HelperConfig();
        (, , ,subscriptionId , , address vrfCoordinator) = helperconfig.activenetwork();
        vm.startBroadcast();
        uint64 subid = VRFCoordinatorV2Mock(vrfCoordinator)
            .createSubscription();
        vm.stopBroadcast();
        return subid;
    }*/
}
contract fundSubscription is Script {
    uint96 _amount = 3 ether;
    function run() external {
        fundsubscription();
    }
    function fundsubscription() public {
        HelperConfig helperconfig = new HelperConfig();
        (
            ,
            ,
            ,
            uint64 subscriptionId,
            ,
            address vrfCoordinator,
            address link
        ) = helperconfig.activenetwork();
        fundSubscription(subscriptionId, vrfCoordinator, link);
    }
    function fundSubscription(
        uint64 _subscriptionId,
        address _vrfCoordinator,
        address _link
    ) public {
        if (block.chainid == 31337) {
            vm.startBroadcast();
            VRFCoordinatorV2Mock(vrfCoordinator).fundSubscription(
                _subscriptionId,
                _amount
            );
            vm.stopBroadcast();
        } else {
            vm.startBroadcast();
            Link(link).transferAndCall(
                _vrfCoordinator,
                _amount,
                abi.encode(_subscriptionId)
            );
            vm.stopBroadcast();
        }
    }
}
contract Addconsumer is script {
    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "Raffle",
            block.chainid
        );
        addconsumer(mostRecentlyDeployed);
    }
    function addconsumer(address raffle) public {
        HelperConfig helperconfig = new HelperConfig();
        (, , , uint64 subscriptionId, , address vrfCoordinator, ) = helperconfig
            .activenetwork();
        AddConsumer(raffle, subscriptionId, vrfCoordinator);
    }
    function AddConsumer(
        address raffle,
        uint64 subscriptionId,
        address vrfCoordinator
    ) public {
        if (block.chainid == 31337) {
            console.log("Adding consumer on ChainId: ", block.chainid);
            vm.startBroadcast();
            VRFCoordinatorV2Mock(vrfCoordinator).addConsumer(
                subscriptionId,
                raffle
            );
            vm.stopBroadcast();
            console.log(
                "Consumer is added to subscriptionId: ",
                subscriptionId
            );
        } else {
            vm.startBroadcast();
            VRFCoordinatorV2(vrfCoordinator).addConsumer(
                subscriptionId,
                raffle
            );
            vm.stopBroadcast();
        }
    }
}
