"""Test the list_out_of_stock_products endpoint."""

import from services.catalog { list_out_of_stock_products }
import from models { Product, Variant }


test "list_out_of_stock_products returns empty list on seeded catalog" {
    # All seeded products have stock > 0
    result = list_out_of_stock_products();
    assert result == [];
}


test "list_out_of_stock_products finds product with all variants out of stock" {
    # Create a test product with all variants having stock_qty = 0
    p_test = Product(id="prod_test_oos", name="Test Out of Stock",
        description="Test product with no stock",
        category_id="cat_001", active=True);
    root ++> p_test;
    p_test ++> Variant(id="var_test_001", price=10.0, color="Red", size="S", material="Cotton", stock_qty=0);
    p_test ++> Variant(id="var_test_002", price=10.0, color="Blue", size="M", material="Cotton", stock_qty=0);
    
    result = list_out_of_stock_products();
    
    # Should find our test product
    ids = [p["id"] for p in result];
    assert "prod_test_oos" in ids;
    
    # Verify the product has the expected structure
    test_prod = [p for p in result if p["id"] == "prod_test_oos"][0];
    assert test_prod["name"] == "Test Out of Stock";
    assert "variants" in test_prod;
}


test "list_out_of_stock_products ignores products with some stock" {
    # Create a test product with mixed stock
    p_mixed = Product(id="prod_test_mixed", name="Test Mixed Stock",
        description="Test product with mixed stock",
        category_id="cat_001", active=True);
    root ++> p_mixed;
    p_mixed ++> Variant(id="var_mixed_001", price=10.0, color="Red", size="S", material="Cotton", stock_qty=0);
    p_mixed ++> Variant(id="var_mixed_002", price=10.0, color="Blue", size="M", material="Cotton", stock_qty=5);
    
    result = list_out_of_stock_products();
    
    # Should NOT find the mixed stock product
    ids = [p["id"] for p in result];
    assert "prod_test_mixed" not in ids;
}


test "list_out_of_stock_products ignores inactive products" {
    # Create an inactive product with all variants out of stock
    p_inactive = Product(id="prod_test_inactive", name="Test Inactive",
        description="Test inactive product",
        category_id="cat_001", active=False);
    root ++> p_inactive;
    p_inactive ++> Variant(id="var_inactive_001", price=10.0, color="Red", size="S", material="Cotton", stock_qty=0);
    
    result = list_out_of_stock_products();
    
    # Should NOT find the inactive product
    ids = [p["id"] for p in result];
    assert "prod_test_inactive" not in ids;
}
