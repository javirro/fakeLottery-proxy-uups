// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract FakeLottery is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 public totalMaxNumber;
    uint256 public maxNumberPerUser;
    uint256 public counter;

    mapping (address => uint256[]) public ticketsData;
    mapping(address => uint256) public ticketsAmount;
    mapping(address => bool) public adminUsers;

    event NewUpdate(address indexed user);
    event ClaimedTicket(address indexed user, uint256 data);

    // Initializer function (replaces constructor for upgradeable contracts). Can only be called once (INITIALIZER MODIFIER)
    function initialize(uint256 initialValue) public initializer {
        __UUPSUpgradeable_init();
        __Ownable_init(msg.sender);
        maxNumberPerUser = initialValue;
        totalMaxNumber = 1000; // to set a default value must be inside the initialize function. Not when declared.
        counter = 0;
        adminUsers[msg.sender] = true;
    }

    function claimTicket(address user) public {
        emit NewUpdate(msg.sender);
        require(ticketsAmount[user] < maxNumberPerUser, "Max tickets reached");
        require(counter < totalMaxNumber, "All tickets claimed");
        uint256 ticketId = counter;
        ticketsData[user].push(ticketId);
        ticketsAmount[user]++;
        counter++;
        emit ClaimedTicket(msg.sender, ticketId);
    }

    function getAmountTicketsForUser(address user_) public view returns (uint256) {
        return ticketsAmount[user_];
    }

    function _authorizeUpgrade(address) internal override  {
        require(adminUsers[msg.sender], "Not authorized to upgrade");
        emit NewUpdate(msg.sender);
    }
}
