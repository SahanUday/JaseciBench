"""Catalog service: categories, products, variants, search."""

import from models { Category, Product, Variant, Order, OrderItem }
import from seed { seed_catalog }


def ensure_seeded() -> None {
    if not [root -->][?:Category] {
        seed_catalog();
    }
}


def category_dict(c: Category) -> dict {
    return {
        "id": c.id,
        "name": c.name,
        "description": c.description,
    };
}


def variant_dict(v: Variant) -> dict {
    return {
        "id": v.id,
        "price": v.price,
        "color": v.color,
        "size": v.size,
        "material": v.material,
        "stock_qty": v.stock_qty,
    };
}


def product_dict(p: Product, include_variants: bool = True) -> dict {
    if not include_variants {
        return {
            "id": p.id,
            "name": p.name,
            "description": p.description,
            "category_id": p.category_id,
            "active": p.active,
        };
    }
    variants = [variant_dict(v) for v in [p -->][?:Variant]];
    return {
        "id": p.id,
        "name": p.name,
        "description": p.description,
        "category_id": p.category_id,
        "active": p.active,
        "variants": variants,
    };
}


def find_variant(variant_id: str) -> Variant | None {
    for p in [root -->][?:Product] {
        for v in [p -->][?:Variant] {
            if v.id == variant_id {
                return v;
            }
        }
    }
    return None;
}


def find_product(product_id: str) -> Product | None {
    for p in [root -->][?:Product] {
        if p.id == product_id {
            return p;
        }
    }
    return None;
}


def:pub list_categories() -> list[dict] {
    ensure_seeded();
    return [category_dict(c) for c in [root -->][?:Category]];
}


def:pub list_products(category_id: str = "") -> list[dict] {
    ensure_seeded();
    products = [root -->][?:Product];
    return [product_dict(p) for p in products if p.active];
}


def:pub get_product(product_id: str) -> dict | None {
    ensure_seeded();
    p = find_product(product_id);
    if p is None {
        return None;
    }
    if not p.active {
        return None;
    }
    return product_dict(p);
}


def:pub search_products(q: str) -> list[dict] {
    ensure_seeded();
    if not q {
        return [];
    }
    q_lower = q.lower();
    matches = [];
    for p in [root -->][?:Product] {
        if not p.active {
            continue;
        }
        if q_lower in p.name.lower() or q_lower in p.description.lower() {
            matches.append(product_dict(p));
        }
    }
    return matches;
}


"""Return top products by total units sold across all OrderItems."""
def:pub most_purchased_products(limit: int) -> list[dict] {
    ensure_seeded();
    
    # Build a map of product_id -> total_quantity
    product_quantities: dict[str, int] = {};
    
    # Iterate all OrderItems and aggregate by product
    for order in [root -->][?:Order] {
        for order_item in [order -->][?:OrderItem] {
            # Find the variant for this order item
            variant = find_variant(order_item.variant_id);
            if variant is None {
                continue;
            }
            
            # Find the product that owns this variant
            found_product_id: str | None = None;
            for p in [root -->][?:Product] {
                for v in [p -->][?:Variant] {
                    if v.id == variant.id {
                        found_product_id = p.id;
                        break;
                    }
                }
                if found_product_id is not None {
                    break;
                }
            }
            
            if found_product_id is None {
                continue;
            }
            
            # Aggregate quantity for this product
            if found_product_id not in product_quantities {
                product_quantities[found_product_id] = 0;
            }
            product_quantities[found_product_id] += order_item.quantity;
        }
    }
    
    # Build list of product info with quantities
    product_list: list[dict] = [];
    for (pid, qty) in product_quantities.items() {
        p = find_product(pid);
        if p is not None and p.active {
            info = product_dict(p, include_variants=False);
            info["total_units_sold"] = qty;
            product_list.append(info);
        }
    }
    
    # Sort by total_units_sold descending (manual bubble sort to avoid lambda issues)
    n = len(product_list);
    for i in range(n) {
        for j in range(0, n - i - 1) {
            if product_list[j]["total_units_sold"] < product_list[j + 1]["total_units_sold"] {
                temp = product_list[j];
                product_list[j] = product_list[j + 1];
                product_list[j + 1] = temp;
            }
        }
    }
    
    # Return top N
    return product_list[:limit];
}
