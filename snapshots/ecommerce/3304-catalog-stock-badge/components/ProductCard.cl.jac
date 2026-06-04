"""Product card: used on catalog and search."""

import from "@jac/runtime" { Link }


def:pub ProductCard(product: any) -> JsxElement {
    return <Link
        to={"/products/" + str(product["id"])}
        className="group block bg-white border border-gray-200 rounded-xl p-4 hover:border-indigo-300 hover:shadow-md transition-all"
    >
        <div className="aspect-[4/3] bg-gradient-to-br from-gray-100 to-gray-50 rounded-lg mb-3 flex items-center justify-center text-gray-300 text-2xl font-light relative">
            {product["name"][0:1]}
            {if product["total_stock_qty"] == 0 {
                <span className="absolute top-2 right-2 bg-red-500 text-white text-xs font-semibold px-2 py-1 rounded">
                    Out of stock
                </span>
            }}
        </div>
        <h3 className="text-sm font-semibold text-gray-900 group-hover:text-indigo-600 transition-colors">
            {product["name"]}
        </h3>
        <p className="text-xs text-gray-500 mt-1 line-clamp-2 leading-relaxed">
            {product["description"]}
        </p>
        <div className="mt-3 flex items-center justify-between">
            <span className="text-xs text-gray-400">
                {str(len(list(product["variants"]))) + " variants"}
            </span>
        </div>
    </Link>;
}
