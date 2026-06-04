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


def:pub search_products(q: str = "", category_id: str = "", min_price: float = 0.0, max_price: float = 0.0) -> list[dict] {
    ensure_seeded();
    q_lower = q.lower() if q else "";
    matches = [];
    for p in [root -->][?:Product] {
        if not p.active {
            continue;
        }
        # Text filter
        if q and not (q_lower in p.name.lower() or q_lower in p.description.lower()) {
            continue;
        }
        # Category filter
        if category_id and p.category_id != category_id {
            continue;
        }
        # Price filter - get minimum variant price
        if min_price > 0.0 or max_price > 0.0 {
            variants = [p -->][?:Variant];
            if len(variants) == 0 {
                continue;
            }
            min_variant_price = min([v.price for v in variants]);
            if min_price > 0.0 and min_variant_price < min_price {
                continue;
            }
            if max_price > 0.0 and min_variant_price > max_price {
                continue;
            }
        }
        matches.append(product_dict(p));
    }
    return matches;
}
