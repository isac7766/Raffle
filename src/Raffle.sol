// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions
//SPDX-licence-Identifier:MIT
pragma solidity 0.8.34;
import {VRFConsumerBaseV2Plus} from "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import {VRFV2PlusClient} from "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

contract Raffle is VRFConsumerBaseV2Plus {
    /* errors */
    error Raffle__NotEnoughEthEntered();
    error timehasnotreached();
    error TransferFailed();
    error Raffle__UpkeepNotNeeded();
    error pleasewait();
    /* type declarations */
    enum RaffleState {
        OPEN,
        CALCULATING
    }
    /* state variable */
    uint16 private constant requestConfirmations = 3;
    uint32 private constant numWords = 1;

    uint256 private immutable i_IntervalTime;
    uint256 private immutable i_ticketvalue;
    uint256 private s_lastTimeStamp;
    address private recent_winner;
    RaffleState private s_raffleState;
    uint256 private s_requestId;
    bytes32 private immutable i_gasslane;
    uint64 private immutable i_subscriptionId;
    uint32 private immutable i_callbackGasLimit;

    address payable[] private s_players;

    // ** Events **
    event EnterredRaffle(address indexed player);
    event RequestedRaffleWinner(uint256 index requestid);

    constructor(
        uint256 ticketvalue,
        uint256 intervaltime,
        bytes32 gasslane,
        uint64 subscriptionId,
        uint32 callbackGasLimit,
        address vrfCoordinator
    ) VRFConsumerBaseV2Plus(vrfCoordinator) {
        i_ticketvalue = ticketvalue;
        i_IntervalTime = intervaltime;
        s_lastTimeStamp = block.timestamp;
        i_gasslane = gasslane;
        i_subscriptionId = subscriptionId;
        i_callbackGasLimit = callbackGasLimit;
        s_raffleState = RaffleState.OPEN;
    }
    function EnterRaffle() external payable {
        //require(msg.value >= i_ticketvalue, "Not enough ETH sent");
        if (s_raffleState != RaffleState.OPEN) {
            revert pleasewait();
        }
        if (msg.value != i_ticketvalue) {
            revert Raffle__NotEnoughEthEntered();
        }
        s_players.push(payable(msg.sender));
        emit EnterredRaffle(msg.sender);
    }
    function checkUpkeep(
        bytes memory /* checkData */
    ) public view returns (bool upkeepNeeded, bytes memory /* performData */) {
        bool timeHasPassed = (block.timestamp - s_lastTimeStamp) >=
            i_IntervalTime;
        bool isOpen = RaffleState.OPEN == s_raffleState;
        bool hasBalance = address(this).balance > 0;
        bool hasPlayers = s_players.length > 0;
        upkeepNeeded = (timeHasPassed && isOpen && hasBalance && hasPlayers);
        return (upkeepNeeded, "0x00");
    }
    function performUpkeep(bytes calldata /* performData */) external {
        /*if (block.timestamp - s_lastTimeStamp < i_IntervalTime) {
            revert timehasnotreached();*/
        (bool upkeepNeeded, ) = checkUpkeep("");
        if (!upkeepNeeded) {
            revert Raffle__UpkeepNotNeeded();
        }
        s_raffleState = RaffleState.CALCULATING;
        s_requestId = s_vrfCoordinator.requestRandomWords(
            VRFV2PlusClient.RandomWordsRequest({
                keyHash: i_gasslane,
                subId: i_subscriptionId,
                requestConfirmations: requestConfirmations,
                callbackGasLimit: i_callbackGasLimit,
                numWords: numWords,
                extraArgs: VRFV2PlusClient._argsToBytes(
                    VRFV2PlusClient.ExtraArgsV1({nativePayment: true})
                )
            })
        );
        emit RequestedRaffleWinner(s_requestId);
    }
    function fulfillRandomWords(
        uint256 /*requestId*/,
        uint256[] calldata _randomWords
    ) internal override {
        uint256 indexofwinner = _randomWords[0] % s_players.length;
        address payable winner = s_players[indexofwinner];
        recent_winner = winner;
        s_raffleState = RaffleState.OPEN;
        s_players = new address payable[](0);
        s_lastTimeStamp = block.timestamp;
        (bool success, ) = winner.call{value: address(this).balance}("");
        if (!success) {
            revert TransferFailed();
        }
    }

    /*
    // ***getter functions***
    function getTicketValue() external view returns (uint256) {
        return i_ticketvalue;
        }*/
    function getinitstate() external view returns (RaffleState) {
        return s_raffleState;
    }
    function getplayers(uint256 indexno) external view returns (address) {
        return s_players[indexno];
    }
}
