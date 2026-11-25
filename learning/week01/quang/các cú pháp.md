**Tạo contract**
`contract nameContract {}`

**Tạo function (public và private)**
`function nameFunction() public {}`
`function nameFunction() private {}`

**Tạo view và pure function**
`function nameFunction() public view returns (type) {}`
`function nameFunction() public pure returns (type) {}`

**Tạo event và emit event**
`event nameEvent(type1 name1, type2 name2);`

```
function nameFunction() public {
    ....
    emit nameEvent(value1, value2);
}P
```

**Keccak256**
`keccak256(abi.encodePacked(x))`

**Mapping**
`mapping(type1 => type2) nameMapping;`

**Struct**

```
struct nameStruct {
    type1 name1;
    type2 name2;
}
```

**Require**
`require(condition, "Error message");`

**Inheritance**
`contract nameContract is nameParentContract {}`

**Import**
`import "path/to/contract.sol";`
