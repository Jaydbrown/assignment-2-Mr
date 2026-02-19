// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract schoolManagementSystem {
    struct Student {
        string name;
        uint256 age;
        bool schoolFees;
    }

    struct Staff {
        string name;
        string classAssigned;
    }
    
    address public owner;
    uint256[] student;
    uint256[] staff;

    constructor() {
        owner = msg.sender;
    }
    
    modifier onlyOwner() {
        require(msg.sender == owner, 'only owner');
        _;
    }

    mapping(uint256 => Student) public students;
    mapping(uint256 => mapping(uint256 => Staff)) public staffs;
    mapping(uint256 => uint256) public balance;

    function RegisterStudent(string memory _name, uint256 _age) public payable {
        require(bytes(_name).length > 0 && _age > 0, "Invalid student details");
        require(msg.value > 0, "School fees must be paid on registration");

        for (uint i = 0; i < student.length; i++) {
            if (keccak256(bytes(students[student[i]].name)) == keccak256(bytes(_name))) {
                revert("Student already registered");
            }
        }

        uint256 newId = student.length + 1;
        student.push(newId);
        students[newId] = Student(_name, _age, true);
    }


    function payStaff(uint256 _staffId) public payable {
        require(msg.value > 0, "Payment must be greater than zero");
        for (uint i = 0; i < staff.length; i++) {
            if (staff[i] == _staffId) {
                balance[_staffId] += msg.value;
                return;
            }
        }
        revert("Staff not found");
    }

    function RegisterStaff(string memory _name, string memory _classAssigned, uint256 _classId) public onlyOwner {
    require(bytes(_name).length > 0, "Invalid staff details");

    for (uint i = 0; i < staff.length; i++) {
        if (keccak256(bytes(staffs[_classId][staff[i]].name)) == keccak256(bytes(_name))) {
            revert("Staff already registered");
        }
    }

    uint256 newId = staff.length + 1;
    staff.push(newId);
    staffs[_classId][newId] = Staff(_name, _classAssigned);
}

    function getStudent(uint256 _studentId) public view returns (string memory, uint256, bool) {
        return (students[_studentId].name, students[_studentId].age, students[_studentId].schoolFees);
    }

     function getStaff(uint256 _classId, uint256 _staffId) public view returns (string memory, string memory) {
    return (staffs[_classId][_staffId].name, staffs[_classId][_staffId].classAssigned);
}

     function pricing(uint256 _amount, uint8 _class, uint256 _studentId) public view returns (uint256) {
        require(_class >= 100 && _class <= 400, "Invalid class");
        require(_amount > 0, "Amount must be greater than zero");
        require(bytes(students[_studentId].name).length > 0, "Student not found");
        if (_class == 100) {
            return 100;
        }
        else if (_class == 200) {
            return 200;
        }
        else if (_class == 300) {
            return 300;
        }
        else if (_class == 400) {
            return 400;
        }
        return 0;
     }

    function paymentStatus(uint256 _studentId) public returns (bool, uint256) {
    require(students[_studentId].schoolFees == false, "school fees already paid");
    students[_studentId].schoolFees = !students[_studentId].schoolFees;
    return (students[_studentId].schoolFees, block.timestamp);
}
}
