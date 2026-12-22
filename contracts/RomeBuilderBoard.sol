// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title RomeBuilderBoard
/// @notice A simple public board where Rome builders post app ideas and
///         progress updates, and other builders upvote them.
/// @dev Holds no funds and has no owner or admin functions.
contract RomeBuilderBoard {
    struct Idea {
        address author;
        string title;
        string body;
        uint256 upvotes;
        uint256 createdAt;
    }

    Idea[] public ideas;
    mapping(uint256 => mapping(address => bool)) public hasUpvoted;

    event IdeaPosted(uint256 indexed id, address indexed author, string title);
    event IdeaUpvoted(uint256 indexed id, address indexed voter, uint256 upvotes);

    function postIdea(string calldata title, string calldata body) external returns (uint256 id) {
        require(bytes(title).length > 0, "title required");
        id = ideas.length;
        ideas.push(Idea(msg.sender, title, body, 0, block.timestamp));
        emit IdeaPosted(id, msg.sender, title);
    }

    function upvote(uint256 id) external {
        require(id < ideas.length, "no such idea");
        require(!hasUpvoted[id][msg.sender], "already upvoted");
        hasUpvoted[id][msg.sender] = true;
        ideas[id].upvotes += 1;
        emit IdeaUpvoted(id, msg.sender, ideas[id].upvotes);
    }

    function ideaCount() external view returns (uint256) {
        return ideas.length;
    }
}
