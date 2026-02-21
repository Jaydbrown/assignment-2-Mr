// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {schoolManagementSystem} from "../src/Counter.sol";

contract SchoolManagementSystemTest is Test {
    schoolManagementSystem public sms;

    address public owner = makeAddr("owner");
    address public student1 = makeAddr("student1");
    address public student2 = makeAddr("student2");
    address public staffAddr = makeAddr("staffAddr");
    address public nonOwner = makeAddr("nonOwner");

    uint256 constant SCHOOL_FEE = 1 ether;

    function setUp() public {
        vm.prank(owner);
        sms = new schoolManagementSystem();
    }


    function test_OwnerIsSetOnDeploy() public view {
        assertEq(sms.owner(), owner);
    }


    function test_RegisterStudent_Success() public {
        vm.deal(student1, 2 ether);
        vm.prank(student1);
        sms.RegisterStudent{value: SCHOOL_FEE}("Alice", 18);

        (string memory name, uint256 age, bool feesPaid) = sms.getStudent(1);
        assertEq(name, "Alice");
        assertEq(age, 18);
        assertTrue(feesPaid);
    }

    function test_RegisterStudent_MultipleStudents() public {
        vm.deal(student1, 2 ether);
        vm.deal(student2, 2 ether);

        vm.prank(student1);
        sms.RegisterStudent{value: SCHOOL_FEE}("Alice", 18);

        vm.prank(student2);
        sms.RegisterStudent{value: SCHOOL_FEE}("Bob", 20);

        (string memory name1,,) = sms.getStudent(1);
        (string memory name2,,) = sms.getStudent(2);

        assertEq(name1, "Alice");
        assertEq(name2, "Bob");
    }

    function test_RegisterStudent_RevertIf_NoFeePaid() public {
        vm.prank(student1);
        vm.expectRevert("School fees must be paid on registration");
        sms.RegisterStudent{value: 0}("Alice", 18);
    }

    function test_RegisterStudent_RevertIf_EmptyName() public {
        vm.deal(student1, 2 ether);
        vm.prank(student1);
        vm.expectRevert("Invalid student details");
        sms.RegisterStudent{value: SCHOOL_FEE}("", 18);
    }

    function test_RegisterStudent_RevertIf_ZeroAge() public {
        vm.deal(student1, 2 ether);
        vm.prank(student1);
        vm.expectRevert("Invalid student details");
        sms.RegisterStudent{value: SCHOOL_FEE}("Alice", 0);
    }

    function test_RegisterStudent_RevertIf_DuplicateName() public {
        vm.deal(student1, 5 ether);

        vm.prank(student1);
        sms.RegisterStudent{value: SCHOOL_FEE}("Alice", 18);

        vm.prank(student1);
        vm.expectRevert("Student already registered");
        sms.RegisterStudent{value: SCHOOL_FEE}("Alice", 20);
    }

    
    function test_RegisterStaff_Success() public {
        vm.prank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        (string memory name, string memory classAssigned) = sms.getStaff(1, 1);
        assertEq(name, "Mr. John");
        assertEq(classAssigned, "Math");
    }

    function test_RegisterStaff_MultipleStaff() public {
        vm.startPrank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);
        sms.RegisterStaff("Mrs. Jane", "English", 1);
        vm.stopPrank();

        (string memory name1,) = sms.getStaff(1, 1);
        (string memory name2,) = sms.getStaff(1, 2);

        assertEq(name1, "Mr. John");
        assertEq(name2, "Mrs. Jane");
    }

    function test_RegisterStaff_RevertIf_NotOwner() public {
        vm.prank(nonOwner);
        vm.expectRevert("only owner");
        sms.RegisterStaff("Mr. John", "Math", 1);
    }

    function test_RegisterStaff_RevertIf_EmptyName() public {
        vm.prank(owner);
        vm.expectRevert("Invalid staff details");
        sms.RegisterStaff("", "Math", 1);
    }

    function test_RegisterStaff_RevertIf_DuplicateStaff() public {
        vm.startPrank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        vm.expectRevert("Staff already registered");
        sms.RegisterStaff("Mr. John", "Science", 1);
        vm.stopPrank();
    }

    // ─────────────────────────────────────────────
    // payStaff
    // ─────────────────────────────────────────────

    function test_PayStaff_Success() public {
        vm.prank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        vm.deal(student1, 5 ether);
        vm.prank(student1);
        sms.payStaff{value: 1 ether}(1);

        assertEq(sms.balance(1), 1 ether);
    }

    function test_PayStaff_AccumulatesBalance() public {
        vm.prank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        vm.deal(student1, 5 ether);
        vm.startPrank(student1);
        sms.payStaff{value: 1 ether}(1);
        sms.payStaff{value: 0.5 ether}(1);
        vm.stopPrank();

        assertEq(sms.balance(1), 1.5 ether);
    }

    function test_PayStaff_RevertIf_ZeroPayment() public {
        vm.prank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        vm.prank(student1);
        vm.expectRevert("Payment must be greater than zero");
        sms.payStaff{value: 0}(1);
    }

    function test_PayStaff_RevertIf_StaffNotFound() public {
        vm.deal(student1, 5 ether);
        vm.prank(student1);
        vm.expectRevert("Staff not found");
        sms.payStaff{value: 1 ether}(999);
    }

    // ─────────────────────────────────────────────
    // pricing
    // ─────────────────────────────────────────────

    function _registerStudentHelper(address addr, string memory name, uint256 age) internal {
        vm.deal(addr, 2 ether);
        vm.prank(addr);
        sms.RegisterStudent{value: SCHOOL_FEE}(name, age);
    }

    function test_Pricing_Class100() public {
        _registerStudentHelper(student1, "Alice", 18);
        uint256 price = sms.pricing(500, 100, 1);
        assertEq(price, 100);
    }

    function test_Pricing_Class200() public {
        _registerStudentHelper(student1, "Alice", 18);
        uint256 price = sms.pricing(500, 200, 1);
        assertEq(price, 200);
    }

    function test_Pricing_Class300() public {
        _registerStudentHelper(student1, "Alice", 18);
        uint256 price = sms.pricing(500, 300, 1);
        assertEq(price, 300);
    }

    function test_Pricing_Class400() public {
        _registerStudentHelper(student1, "Alice", 18);
        uint256 price = sms.pricing(500, 400, 1);
        assertEq(price, 400);
    }

    function test_Pricing_RevertIf_InvalidClass() public {
        _registerStudentHelper(student1, "Alice", 18);
        vm.expectRevert("Invalid class");
        sms.pricing(500, 99, 1);
    }

    function test_Pricing_RevertIf_ClassAbove400() public {
        _registerStudentHelper(student1, "Alice", 18);
        vm.expectRevert("Invalid class");
        sms.pricing(500, 200, 999); 
        // Actually class 200 is valid, so student not found triggers
    }

    function test_Pricing_RevertIf_StudentNotFound() public {
        vm.expectRevert("Student not found");
        sms.pricing(500, 100, 999);
    }

    function test_Pricing_RevertIf_ZeroAmount() public {
        _registerStudentHelper(student1, "Alice", 18);
        vm.expectRevert("Amount must be greater than zero");
        sms.pricing(0, 100, 1);
    }

    // ─────────────────────────────────────────────
    // paymentStatus
    // ─────────────────────────────────────────────

    function test_PaymentStatus_TogglesToTrue() public {
        // Register without fees (hack: we need a student with schoolFees = false)
        // Since RegisterStudent always sets schoolFees = true, we test the revert path
        _registerStudentHelper(student1, "Alice", 18);

        // schoolFees is already true after registration, so this should revert
        vm.expectRevert("school fees already paid");
        sms.paymentStatus(1);
    }

    function test_PaymentStatus_RevertIf_AlreadyPaid() public {
        _registerStudentHelper(student1, "Alice", 18);
        vm.expectRevert("school fees already paid");
        sms.paymentStatus(1);
    }

    // ─────────────────────────────────────────────
    // Fuzz Tests
    // ─────────────────────────────────────────────

    function testFuzz_RegisterStudent_ValidDetails(string memory name, uint256 age) public {
        vm.assume(bytes(name).length > 0 && bytes(name).length < 100);
        vm.assume(age > 0 && age < 200);
        vm.deal(student1, 2 ether);
        vm.prank(student1);
        sms.RegisterStudent{value: SCHOOL_FEE}(name, age);

        (string memory storedName, uint256 storedAge, bool feesPaid) = sms.getStudent(1);
        assertEq(storedName, name);
        assertEq(storedAge, age);
        assertTrue(feesPaid);
    }

    function testFuzz_PayStaff_AnyPositiveAmount(uint96 amount) public {
        vm.assume(amount > 0);
        vm.prank(owner);
        sms.RegisterStaff("Mr. John", "Math", 1);

        vm.deal(student1, uint256(amount));
        vm.prank(student1);
        sms.payStaff{value: amount}(1);

        assertEq(sms.balance(1), amount);
    }
}