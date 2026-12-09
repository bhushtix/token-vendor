pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    /////////////////
    /// Errors //////
    /////////////////
 
    error InvalidEthAmount();
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    error InvalidTokenAmount();
    error InsufficientVendorEthBalance(uint256 available, uint256 required);

    //////////////////////
    /// State Variables //
    //////////////////////
    uint256 public constant tokensPerEth = 100;

    YourToken public immutable yourToken;

    ////////////////
    /// Events /////
    ////////////////

    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);


    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function buyTokens() external payable {
        if(msg.value == 0) {
            revert InvalidEthAmount();
        }
        uint256 vendorBalance = yourToken.balanceOf(address(this));
        uint256 amountOfTokens = tokensPerEth * msg.value;

        if(vendorBalance < tokensPerEth * msg.value) {
            revert InsufficientVendorTokenBalance(vendorBalance, amountOfTokens);
        }

        yourToken.transfer(msg.sender, amountOfTokens);

        emit BuyTokens(msg.sender, msg.value, amountOfTokens);

    }

    function withdraw() public onlyOwner {
        uint256 totalAmount = address(this).balance;
        (bool success, ) = owner().call{value: totalAmount}("");
        if(!success) {
            revert EthTransferFailed(owner(), totalAmount);
        }

    }

    function sellTokens(uint256 amount) public {
        if(amount == 0) {
            revert InvalidTokenAmount();
        }

        uint256 returnEth = amount / tokensPerEth;
        uint256 vendorEthBalance = address(this).balance;

        yourToken.transferFrom(msg.sender, address(this), amount); 
        
        if(vendorEthBalance < returnEth) {
            revert InsufficientVendorEthBalance(vendorEthBalance, returnEth);
        }
        
        (bool success, ) = msg.sender.call{value: returnEth}("");  
        
        if(!success) {
            revert EthTransferFailed(msg.sender, returnEth);
        }

        emit SellTokens(msg.sender, amount, returnEth);
    }
}
