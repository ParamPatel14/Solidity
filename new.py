import heapq

def solution(state, operations):
    """
    Solves the problem using an efficient min-heap (heapq) approach.

    :param state: The initial binary list (e.g., [0, 1, 0]).
    :param operations: The list of operations as strings.
    :return: The final state as a binary string.
    """
    
    # 1. Initialization: O(N)
    # Create a list of all initial '0' indices
    zero_indices = [i for i, val in enumerate(state) if val == 0]
    
    # Turn the list into a min-heap in-place
    heapq.heapify(zero_indices)
    
    # 2. Process Operations: O(M log K)
    for op in operations:
        if op == "L":
            # 3a. Clean out "stale" indices.
            # These are indices in the heap that now point to a '1'
            # (set by a previous 'L' and not yet cleared by a 'C').
            while zero_indices and state[zero_indices[0]] == 1:
                heapq.heappop(zero_indices)
            
            # 3b. If the heap isn't empty after cleaning,
            # we've found the true smallest index for a '0'.
            if zero_indices:
                smallest_index = heapq.heappop(zero_indices)
                state[smallest_index] = 1
            # If the heap was empty, do nothing.
                
        else:
            # Handle the "C{index}" operation
            # 4a. Parse the index
            index_to_clear = int(op[1:])
            
            # 4b. Only add to heap if we are flipping a '1' to a '0'.
            # This prevents adding duplicate indices to the heap.
            if state[index_to_clear] == 1:
                state[index_to_clear] = 0
                heapq.heappush(zero_indices, index_to_clear)
            else:
                # If it's already 0, just set it to 0.
                state[index_to_clear] = 0
                
    # 5. Final Result: O(N)
    return "".join(map(str, state))

# --- Main Function and Test Runner ---

def run_test(test_name, state, operations, expected_output, test_num):
    """
    A helper function to run a single test case and print the result.
    Returns 1 if passed, 0 if failed.
    """
    # We must clone the state list to prevent modification
    state_clone = state.copy()
    
    actual_output = solution(state_clone, operations)
    
    if actual_output == expected_output:
        print(f"[Test {test_num}: {test_name}]... ✅ PASSED")
        return 1
    else:
        print(f"[Test {test_num}: {test_name}]... ❌ FAILED")
        print(f"  Initial State: {state}")
        print(f"  Operations:    {operations}")
        print(f"  Expected:      {expected_output}")
        print(f"  Actual:        {actual_output}")
        return 0

if __name__ == "__main__":
    """
    The main block to run all test cases.
    """
    test_count = 0
    passed_count = 0

    print("🚀 Starting Test Runner...\n")

    # Test 1: Provided Example 1
    state1 = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    ops1 = ["L", "L", "C0", "L", "C3"]
    expected1 = "1100000000"
    test_count += 1
    passed_count += run_test("Provided Example 1", state1, ops1, expected1, test_count)

    # Test 2: Provided Example 2
    state2 = [1, 0]
    ops2 = ["L", "L", "C1"]
    expected2 = "10"
    test_count += 1
    passed_count += run_test("Provided Example 2", state2, ops2, expected2, test_count)

    # Test 3: All 1s (Empty Heap)
    state3 = [1, 1, 1]
    ops3 = ["L", "L"]
    expected3 = "111"
    test_count += 1
    passed_count += run_test("All 1s (Empty Heap)", state3, ops3, expected3, test_count)

    # Test 4: All 1s, "C" creates new 0s
    state4 = [1, 1, 1]
    ops4 = ["C1", "L", "C0", "L"]
    expected4 = "111"
    test_count += 1
    passed_count += run_test("All 1s with 'C' ops", state4, ops4, expected4, test_count)
    
    # Test 5: Rapid L/C on same index (Stale Heap)
    state5 = [0, 0]
    ops5 = ["L", "C0", "L", "C0", "L"]
    expected5 = "10"
    test_count += 1
    passed_count += run_test("Rapid L/C (Stale Heap)", state5, ops5, expected5, test_count)

    # Test 6: "C" on an existing 0 (No Duplicates)
    state6 = [0, 0]
    ops6 = ["C0", "L"]
    expected6 = "10"
    test_count += 1
    passed_count += run_test("'C' on existing 0", state6, ops6, expected6, test_count)
    
    # Test 7: Empty State and Ops
    state7 = []
    ops7 = []
    expected7 = ""
    test_count += 1
    passed_count += run_test("Empty State and Ops", state7, ops7, expected7, test_count)
    
    # Test 8: Empty Ops only
    state8 = [0, 1, 0]
    ops8 = []
    expected8 = "010"
    test_count += 1
    passed_count += run_test("Empty Ops only", state8, ops8, expected8, test_count)

    # Test 9: "C" on a '1' at the end
    state9 = [0, 0, 0, 0, 1]
    ops9 = ["L", "L", "C4", "L", "L", "L"]
    expected9 = "11111"
    test_count += 1
    passed_count += run_test("'C' on a trailing '1'", state9, ops9, expected9, test_count)

    # --- Summary ---
    print("\n--- Test Summary ---")
    print(f"Total Tests: {test_count}")
    print(f"Tests Passed: {passed_count}")
    print(f"Tests Failed: {test_count - passed_count}")
    print("✅ All tests passed!" if passed_count == test_count else "❌ Some tests failed.")