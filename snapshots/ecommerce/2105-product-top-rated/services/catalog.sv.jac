"""Catalog service: categories, products, variants, search."""

import from models { Category, Product, Variant, Review }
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


def:pub top_rated_products(limit: int) -> list[dict] {
    ensure_seeded();
    products = [root -->][?:Product];
    
    # Build list of (product, average_rating) tuples
    product_ratings = [];
    for p in products {
        if not p.active {
            continue;
        }
        reviews = [p -->][?:Review];
        if not reviews {
            avg_rating = 0.0;
        } else {
            avg_rating = sum([r.rating for r in reviews]) / len(reviews);
        }
        product_ratings.append((p, avg_rating));
    }
    
    # Sort by rating descending
    sorted_products = sorted(product_ratings, key=lambda(x: tuple) -> float { return x[1]; }, reverse=True);
    
    # Take top limit and convert to dicts
    result = [];
    for i in range(min(limit, len(sorted_products))) {
        item = sorted_products[i];
        p = item[0];
        result.append(product_dict(p));
    }
    
    return result;
}
