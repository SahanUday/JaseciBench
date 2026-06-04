"""Catalog service: categories, products, variants, search."""

import from models { Category, Product, Variant }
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


def:pub list_out_of_stock_products() -> list[dict] {
    ensure_seeded();
    products = [root -->][?:Product];
    out_of_stock = [];
    for p in products {
        if not p.active {
            continue;
        }
        variants = [p -->][?:Variant];
        if len(variants) == 0 {
            continue;
        }
        all_out_of_stock = True;
        for v in variants {
            if v.stock_qty > 0 {
                all_out_of_stock = False;
                break;
            }
        }
        if all_out_of_stock {
            out_of_stock.append(product_dict(p));
        }
    }
    return out_of_stock;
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
