// SPDX-License-Identifier: MIT
pragma solidity ^0.8.9;

import "hardhat/console.sol"; // For debugging

contract BlueCarbonRegistry {
    address public admin; // The person who deploys the contract

    struct Project {
        uint projectId;
        string projectName;
        string location;
        address projectOwner; // NGO's wallet address
        string dataHash; // We will just pretend to put a hash here
        bool isApproved;
    }

    uint public projectCount;
    mapping(uint => Project) public projects; // Maps a project ID to its details
    mapping(address => uint) public carbonCredits; // Maps an address to its credit balance

    event ProjectRegistered(uint id, string name, address owner);
    event CreditsMinted(address to, uint amount);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action.");
        _;
    }

    function registerProject(string memory _name, string memory _location, string memory _dataHash) public {
        projectCount++;
        projects[projectCount] = Project(
            projectCount,
            _name,
            _location,
            msg.sender, // The caller of the function is the owner
            _dataHash,
            false // Projects start as unapproved
        );
        emit ProjectRegistered(projectCount, _name, msg.sender);
    }

    function approveAndMint(uint _projectId, uint _creditAmount) public onlyAdmin {
        require(_projectId > 0 && _projectId <= projectCount, "Project does not exist.");
        Project storage projectToApprove = projects[_projectId];
        require(!projectToApprove.isApproved, "Project already approved.");

        projectToApprove.isApproved = true;
        carbonCredits[projectToApprove.projectOwner] += _creditAmount;

        emit CreditsMinted(projectToApprove.projectOwner, _creditAmount);
    }
}
