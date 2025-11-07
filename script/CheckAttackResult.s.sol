// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/interfaces/CommonInterfaces.sol";

interface ILendingCheck {
    function getPosition(address user) external view returns (uint256 collateral, uint256 borrowed, bool healthy);
}

contract CheckAttackResult is Script {
    function run() external view {
        // Addresses from deployment
        address attacker = 0xdaE97900D4B184c5D2012dcdB658c008966466DD;
        address dai = 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0;
        address lending = 0x322813Fd9A801c5507c9de605d63CEA4f2CE6c44;
        address tokenA = 0x5FbDB2315678afecb367f032d93F642f64180aa3;
        address tokenB = 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512;
        
        console.log("\n=== ATTACK RESULT VERIFICATION ===\n");
        
        // Check attacker's DAI balance (the profit)
        uint256 attackerDAI = IERC20(dai).balanceOf(attacker);
        console.log("Attacker's DAI Balance (PROFIT):", attackerDAI / 1e18, "DAI");
        
        // Check attacker's initial tokenA
        uint256 attackerTokenA = IERC20(tokenA).balanceOf(attacker);
        console.log("Attacker's TokenA Balance:", attackerTokenA / 1e18, "TokenA");
        
        // Check lending protocol's DAI (should be drained)
        uint256 lendingDAI = IERC20(dai).balanceOf(lending);
        console.log("\nLending Protocol's Remaining DAI:", lendingDAI / 1e18, "DAI");
        
        // Get borrow info from lending
        try ILendingCheck(lending).getPosition(attacker) returns (uint256 collateral, uint256 borrowed, bool healthy) {
            console.log("Attacker's Debt:", borrowed / 1e18, "DAI");
            console.log("Attacker's Collateral:", collateral / 1e18, "TokenA");
            console.log("Position Healthy:", healthy);
        } catch {
            console.log("Could not fetch position information");
        }
        
        console.log("\n=== PROOF OF SUCCESS ===");
        if (attackerDAI > 0) {
            console.log("SUCCESS! Attacker gained", attackerDAI / 1e18, "DAI");
            console.log("This proves the oracle manipulation attack worked!");
        } else {
            console.log("Attack did not succeed or profit was returned");
        }
        
        console.log("\n=== HOW IT WORKED ===");
        console.log("1. Attacker flash borrowed 20,000 TokenA");
        console.log("2. This changed the pool ratio, making TokenA appear cheaper");
        console.log("3. Oracle read the manipulated price from the pool");
        console.log("4. Attacker deposited small collateral but borrowed large DAI");
        console.log("5. Attacker repaid flash loan and kept the DAI profit");
        console.log("\n");
    }
}

