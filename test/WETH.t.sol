// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/WETH.sol";

contract WETHTest is Test {
    WETH weth;
    address user = makeAddr("user");
    address friend = makeAddr("friend");

    function setUp() public {
        weth = new WETH();
        vm.deal(user, 10 ether);
    }

    function testDepositMintsOneToOne() public {
        vm.prank(user);
        weth.deposit{value: 2 ether}();
        assertEq(weth.balanceOf(user), 2 ether);
        assertEq(weth.totalSupply(), 2 ether);
        assertEq(address(weth).balance, 2 ether);
    }

    function testPartialWithdrawReturnsEth() public {
        vm.startPrank(user);
        weth.deposit{value: 2 ether}();
        uint256 ethBefore = user.balance;
        weth.withdraw(0.5 ether);
        vm.stopPrank();
        assertEq(user.balance, ethBefore + 0.5 ether);
        assertEq(weth.balanceOf(user), 1.5 ether);
        assertEq(weth.totalSupply(), 1.5 ether);
    }

    function testTransfer() public {
        vm.startPrank(user);
        weth.deposit{value: 1 ether}();
        weth.transfer(friend, 0.4 ether);
        vm.stopPrank();
        assertEq(weth.balanceOf(user), 0.6 ether);
        assertEq(weth.balanceOf(friend), 0.4 ether);
    }

    function testWithdrawMoreThanBalanceReverts() public {
        vm.startPrank(user);
        weth.deposit{value: 1 ether}();
        vm.expectRevert("not enough WETH");
        weth.withdraw(2 ether);
        vm.stopPrank();
    }
}
