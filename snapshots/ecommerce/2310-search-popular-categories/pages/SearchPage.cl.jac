"""Search page: search products by query."""

sv import from ..services.catalog { search_products, popular_categories }
import from ..components.ProductCard { ProductCard }


def:pub SearchPage() -> JsxElement {
    has query: str = "";
    has results: list = [];
    has searching: bool = False;
    has searched: bool = False;
    has popular: list = [];

    async can with entry {
        result = await popular_categories();
        popular = result if result else [];
    }

    async def do_search(e: FormEvent) -> None {
        e.preventDefault();
        if not query.strip() { return; }
        searching = True;
        result = await search_products(query);
        results = result if result else [];
        searching = False;
        searched = True;
    }

    def select_category(name: str) -> None {
        query = name;
    }

    return <div className="max-w-6xl mx-auto px-6 py-8">
        <h1 className="text-3xl font-bold text-gray-900 mb-6">Search Products</h1>

        <form onSubmit={do_search} className="flex gap-2 mb-8">
            <input
                type="text"
                value={query}
                onChange={lambda e: ChangeEvent { query = e.target.value; }}
                placeholder="Try 'shirt', 'coffee', 'wireless'..."
                className="flex-1 px-4 py-2.5 border border-gray-300 rounded-lg focus:outline-none focus:border-indigo-600 focus:ring-2 focus:ring-indigo-100"
            />
            <button
                type="submit"
                className="px-6 py-2.5 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold rounded-lg"
            >
                Search
            </button>
        </form>

        {if len(popular) > 0 {
            <div className="mb-6">
                <span className="text-gray-700 font-medium mr-3">Popular:</span>
                {for cat in popular {
                    <button
                        key={cat["id"]}
                        onClick={lambda e: MouseEvent { select_category(str(cat["name"])); }}
                        className="px-4 py-2 mr-2 mb-2 bg-gray-100 hover:bg-gray-200 text-gray-800 rounded-lg border border-gray-300"
                    >
                        {cat["name"]}
                    </button>
                }}
            </div>
        }}

        {(<p className="text-gray-500">Searching...</p>) if searching else None}
        {(<div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            {[<ProductCard key={p["id"]} product={p} /> for p in results]}
        </div>) if len(results) > 0 else None}
    </div>;
}
