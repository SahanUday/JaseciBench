"""Catalog page: list categories + products."""

sv import from ..services.catalog { list_categories, list_products }
import from ..components.ProductCard { ProductCard }


def:pub CatalogPage() -> JsxElement {
    has categories: list = [];
    has products: list = [];
    has loading: bool = True;
    has selected_cat: str = "";

    async can with entry {
        cats_result = await list_categories();
        categories = cats_result if cats_result else [];
        prods_result = await list_products("");
        products = prods_result if prods_result else [];
        loading = False;
    }

    return <div className="max-w-6xl mx-auto px-6 py-8">
        <div className="mb-8">
            <h1 className="text-3xl font-bold text-gray-900 tracking-tight">Catalog</h1>
            <p className="text-gray-600 mt-1">Browse our products by category.</p>
        </div>

        {(<div className="flex flex-wrap gap-2 mb-6">
            {[<span key={cat["id"]} className="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-blue-100 text-blue-800">
                {cat["name"]}
            </span> for cat in categories]}
        </div>) if not loading and len(categories) > 0 else None}

        {(<p className="text-gray-500">Loading...</p>) if loading else None}
        {(<div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {[<ProductCard key={p["id"]} product={p} /> for p in products]}
        </div>) if not loading else None}
        {(<p className="text-gray-500 text-center py-12">No products in this category.</p>) if not loading and len(products) == 0 else None}
    </div>;
}
