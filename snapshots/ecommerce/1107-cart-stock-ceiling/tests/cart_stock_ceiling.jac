"""Test that add_to_cart enforces stock ceiling across cumulative calls."""

import from services.cart { add_to_cart, clear_cart, get_cart }
import from services.catalog { find_variant }


test "add_to_cart rejects when existing + new exceeds stock" {
    # var_001 has stock_qty = 10
    # User adds 5, then tries to add 8 more (total 13 > 10)
    target = "user_stock_ceiling_test";
    clear_cart(target);
    
    # First add: 5 items (should succeed)
    result1 = add_to_cart(target, "var_001", 5);
    assert "id" in result1;
    assert result1["quantity"] == 5;
    
    # Second add: 8 more items (5 + 8 = 13 > 10, should fail)
    result2 = add_to_cart(target, "var_001", 8);
    assert "error" in result2;
    assert result2["error"] == "Insufficient stock";
    assert result2["status"] == 400;
    
    # Cart should still have only 5 items
    cart = get_cart(target);
    assert cart["items"][0]["quantity"] == 5;
    
    clear_cart(target);
}


test "add_to_cart succeeds when existing + new is within stock" {
    # var_001 has stock_qty = 10
    # User adds 5, then adds 3 more (total 8 <= 10)
    target = "user_stock_ceiling_test2";
    clear_cart(target);
    
    # First add: 5 items
    result1 = add_to_cart(target, "var_001", 5);
    assert "id" in result1;
    assert result1["quantity"] == 5;
    
    # Second add: 3 more items (5 + 3 = 8 <= 10, should succeed)
    result2 = add_to_cart(target, "var_001", 3);
    assert "id" in result2;
    assert result2["quantity"] == 8;
    
    # Cart should have 8 items total
    cart = get_cart(target);
    assert cart["items"][0]["quantity"] == 8;
    
    clear_cart(target);
}


test "add_to_cart succeeds when existing + new equals stock exactly" {
    # var_001 has stock_qty = 10
    # User adds 5, then adds 5 more (total 10 == 10)
    target = "user_stock_ceiling_test3";
    clear_cart(target);
    
    # First add: 5 items
    result1 = add_to_cart(target, "var_001", 5);
    assert result1["quantity"] == 5;
    
    # Second add: 5 more items (5 + 5 = 10 == 10, should succeed)
    result2 = add_to_cart(target, "var_001", 5);
    assert result2["quantity"] == 10;
    
    # Cart should have exactly 10 items
    cart = get_cart(target);
    assert cart["items"][0]["quantity"] == 10;
    
    clear_cart(target);
}


test "add_to_cart still rejects when first add exceeds stock" {
    # var_001 has stock_qty = 10
    # User tries to add 15 items in one call (should fail)
    target = "user_stock_ceiling_test4";
    clear_cart(target);
    
    result = add_to_cart(target, "var_001", 15);
    assert "error" in result;
    assert result["error"] == "Insufficient stock";
    assert result["status"] == 400;
    
    # Cart should be empty
    cart = get_cart(target);
    assert cart["total"] == 0.0;
}
