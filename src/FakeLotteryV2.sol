// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

//! Really important to add this line to indicate the contract we are upgrading from. MUST match the exact name of the original contract and follow this format

/// @custom:oz-upgrades-from FakeLottery
contract FakeLotteryV2 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    // Original state variables (DO NOT CHANGE ORDER)
    uint256 public totalMaxNumber;
    uint256 public maxNumberPerUser;
    uint256 public counter;

    mapping (address => uint256[]) public ticketsData;
    mapping(address => uint256) public ticketsAmount;
    mapping(address => bool) public adminUsers;

    // NEW state variables for V2 (APPEND ONLY)
    uint256 public version;
    uint256 public ticketPrice;
    bool public lotteryActive;
    mapping(address => uint256) public userWinnings;

    // Original events
    event NewUpdate(address indexed user);
    event ClaimedTicket(address indexed user, uint256 data);

    // NEW events for V2
    event LotteryStatusChanged(bool active);
    event TicketPriceChanged(uint256 newPrice);
    event WinningsAdded(address indexed user, uint256 amount);
    event VersionUpgraded(uint256 newVersion);

    // Original initialize function (UNCHANGED)
    function initialize(uint256 initialValue) public initializer {
        __UUPSUpgradeable_init();
        __Ownable_init(msg.sender);
        maxNumberPerUser = initialValue;
        totalMaxNumber = 1000;
        counter = 0;
        adminUsers[msg.sender] = true;
    }

    // NEW: Initialize V2 specific variables
    // Adding the starting function for V2 to set default values for variables.
    function initializeV2() public {
        require(adminUsers[msg.sender], "Not authorized");
        require(version == 0, "Already initialized V2");
        version = 2;
        ticketPrice = 0.01 ether;
        lotteryActive = true;
        emit VersionUpgraded(2);
        emit NewUpdate(msg.sender);
    }

    // Original function (UNCHANGED)
    function claimTicket(address user) public {
        emit NewUpdate(msg.sender);
        require(ticketsAmount[user] < maxNumberPerUser, "Max tickets reached");
        require(counter < totalMaxNumber, "All tickets claimed");
        require(lotteryActive, "Lottery is not active"); // NEW: Added lottery status check
        
        uint256 ticketId = counter;
        ticketsData[user].push(ticketId);
        ticketsAmount[user]++;
        counter++;
        emit ClaimedTicket(msg.sender, ticketId);
    }

    // Original function (UNCHANGED)
    function getAmountTicketsForUser(address user_) public view returns (uint256) {
        return ticketsAmount[user_];
    }

    // NEW FUNCTIONS for V2

    // Get contract version
    function getVersion() public view returns (uint256) {
        return version;
    }

    // Set ticket price (admin only)
    function setTicketPrice(uint256 _price) public {
        require(adminUsers[msg.sender], "Not authorized");
        ticketPrice = _price;
        emit TicketPriceChanged(_price);
        emit NewUpdate(msg.sender);
    }

    // Get current ticket price
    function getTicketPrice() public view returns (uint256) {
        return ticketPrice;
    }

    // Toggle lottery status (admin only)
    function toggleLotteryStatus() public {
        require(adminUsers[msg.sender], "Not authorized");
        lotteryActive = !lotteryActive;
        emit LotteryStatusChanged(lotteryActive);
        emit NewUpdate(msg.sender);
    }

    // Check if lottery is active
    function isLotteryActive() public view returns (bool) {
        return lotteryActive;
    }

    // Add winnings for user (admin only)
    function addWinnings(address user, uint256 amount) public {
        require(adminUsers[msg.sender], "Not authorized");
        userWinnings[user] += amount;
        emit WinningsAdded(user, amount);
        emit NewUpdate(msg.sender);
    }

    // Get user winnings
    function getUserWinnings(address user) public view returns (uint256) {
        return userWinnings[user];
    }

    // Add admin user (admin only)
    function addAdmin(address newAdmin) public {
        require(adminUsers[msg.sender], "Not authorized");
        adminUsers[newAdmin] = true;
        emit NewUpdate(msg.sender);
    }

    // Remove admin user (admin only)
    function removeAdmin(address admin) public {
        require(adminUsers[msg.sender], "Not authorized");
        require(admin != msg.sender, "Cannot remove yourself");
        adminUsers[admin] = false;
        emit NewUpdate(msg.sender);
    }

    // Check if address is admin
    function isAdmin(address user) public view returns (bool) {
        return adminUsers[user];
    }

    // Get lottery stats
    function getLotteryStats() public view returns (
        uint256 _totalMaxNumber,
        uint256 _counter,
        uint256 _remainingTickets,
        bool _isActive,
        uint256 _ticketPrice,
        uint256 _version
    ) {
        return (
            totalMaxNumber,
            counter,
            totalMaxNumber - counter,
            lotteryActive,
            ticketPrice,
            version
        );
    }

    // Original authorization function (UNCHANGED)
    function _authorizeUpgrade(address) internal override  {
        require(adminUsers[msg.sender], "Not authorized to upgrade");
        emit NewUpdate(msg.sender);
    }
}