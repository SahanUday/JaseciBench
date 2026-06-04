"""Test script to verify total_stock_qty calculation."""

import from models { Category, Product, Variant }
import from services.catalog { product_dict, list_products }
import from seed { seed_catalog }

with entry {
    seed_catalog();
    
    products = list_products("");
    
    print("Products with stock information:");
    print("=" * 60);
    
    for p in products {
        print(f"Product: {p['name']}");
        print(f"  Total Stock: {p['total_stock_qty']}");
        print(f"  Variants: {str(len(list(p['variants'])))}");
        for v in list(p["variants"]) {
            print(f"    - {v['color']} {v['size']}: {v['stock_qty']} units");
        }
        print("");
    }
}
