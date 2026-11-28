//SPDX Licence Identifier:MIT
pragma solidity 0.8.34;
import {Test, console} from "forge-std/Test.sol";
import {Raffle} from "../src/Raffle.sol";
import {DeployRaffle} from "../script/DeployRaffle.s.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";
import {VRFCoordinatorV2Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2Mock.sol";
contract RaffleTest is Test {
    // ** Events **
    event EnterredRaffle(address indexed player);
    address user = makeAddr("IA");
    uint256 constant startinguserbalance;
    uint256 ticketvalue;
    uint256 intervaltime;
    bytes32 gasslane;
    uint64 subscriptionId;
    uint32 callbackGasLimit;
    address vrfCoordinator;
    Raffle raffle;
    HelperConfig helperconfig;

    function setUp() external {
        DeployRaffle deployraffle = new DeployRaffle();
        (raffle, helperconfig) = deployraffle.run();
        (
            ticketvalue,
            intervaltime,
            gasslane,
            callbackGasLimit,
            vrfCoordinator
        ) = helperconfig.activenetwork();
        vm.deal(user, 1 ether);
    }
    modifier raffleEnteredAndTimePassed() {
        vm.prank(user);
        raffle.EnterRaffle{value: 0.1 ether}();
        vm.warp(block.timestamp + intervaltime + 1);
        vm.roll(block.number + 1);
        _;
    }
    function testraffleinitializationinopenstate() public {
        assertEq(raffle.getinitstate(), raffle.RaffleState.OPEN);
    }
    function testenterraffle() public {
        vm.expectRevert();
        vm.prank(user);
        raffle.EnterRaffle{value: 0.1 ether}();
    }
    function testraffleisupdatingplayer() public {
        vm.prank(user);
        raffle.EnterRaffle{value: 0.1 ether}();
        assert(raffle.getplayers(0) == user);
    }
    function testeventisemmiting() public {
        vm.prank(user);
        vm.expectEmit(true, false, false, false, address(raffle));
        emit EnterredRaffle(user);
        raffle.EnterRaffle{value: 0.1 ether}();
    }
    function testCantEnterWhenRaffleIsCalculating()
        public
        raffleEnteredAndTimePassed
    {
        raffle.performUpkeep("");

        vm.expectRevert(Raffle.Raffle__RaffleNotOpen.selector);
        vm.prank(PLAYER);
        raffle.enterRaffle{value: entranceFee}();
    }
    function testcheckupkeepreturnfalseifithasnobalance() public {
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);
        (bool upkeepneeded, ) = raffle.checkUpkeep("");
        assert(upkeepneeded == false);
    }
    function testperformupkeeptrigerifneeded()
        public
        raffleEnteredAndTimePassed
    {
        raffle.performukeep("");
    }
    function testperformupkeepfailifnotneeded() public {
        vm.expectRevert();
        raffle.performukeep("");
    }
}
// What if I need to test using the output of an event?
function testPerformUpkeepUpdatesRaffleStateAndEmitsRequestId()
    public
    raffleEnteredAndTimePassed
{
    // Act
    vm.recordLogs();
    raffle.performUpkeep("");

    Vm.Log[] memory entries = vm.getRecordedLogs();
    bytes32 requestId = entries[1].topics[1];

    Raffle.RaffleState rState = raffle.getRaffleState();

    assert(uint256(requestId) > 0);
    assert(uint256(rState) == 1);
}
function testFulfillRandomWordsCanOnlyBeCalledAfterPerformUpkeep(
    uint256 randomRequestId
) public raffleEnteredAndTimePassed {
    // Arrange
    vm.expectRevert("nonexistent request");

    VRFCoordinatorV2Mock(vrfCoordinator).fulfillRandomWords(
        randomRequestId,
        address(raffle)
    );
}
function testFulfillRandomWordsPicksAWinnerResetsAndSendsMoney()
    public
    raffleEnteredAndTimePassed
{
    // Arrange
    uint256 additionalEntrants = 5;
    uint256 startingIndex = 1;
    for (
        uint256 i = startingIndex;
        i < startingIndex + additionalEntrants;
        i++
    ) {
        address player = address(uint160(i));
        hoax(player, 1 ether);
        raffle.enterRaffle{value: entranceFee}();
    }

    uint256 prize = entranceFee * (additionalEntrants + 1);

    vm.recordLogs();
    raffle.performUpkeep(""); // emit requestId
    Vm.Log[] memory entries = vm.getRecordedLogs();
    bytes32 requestId = entries[1].topics[1];

    uint256 previousTimeStamp = raffle.getLastTimeStamp();

    VRFCoordinatorV2Mock(vrfCoordinator).fulfillRandomWords(
        uint256(requestId),
        address(raffle)
    );

    // Assert
    assert(uint256(raffle.getRaffleState()) == 0);
    assert(raffle.getRecentWinner() != address(0));
    assert(raffle.getLengthOfPlayers() == 0);
    assert(previousTimeStamp < raffle.getLastTimeStamp());
    assert(raffle.getRecentWinner().balance == STARTING_USER_BALANCE + prize);
}
