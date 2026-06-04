"""Order detail page: view one order with line items and payments."""

import from "@jac/runtime" { useParams, Link }
sv import from ..services.orders { get_order, cancel_order }


def:pub OrderDetailPage() -> JsxElement {
    has order: any = None;
    has loading: bool = True;

    params = useParams();
    oid: str = str(params["id"]) if params["id"] else "";

    async def refresh() -> None {
        result = await get_order(oid);
        order = result;
        loading = False;
    }

    async can with entry {
        await refresh();
    }

    async def do_cancel() -> None {
        await cancel_order(oid);
        await refresh();
    }

    if loading {
        return <div className="max-w-4xl mx-auto px-6 py-12 text-gray-500">Loading...</div>;
    }

    if not order {
        return <div className="max-w-4xl mx-auto px-6 py-12">
            <Link to="/orders" className="text-blue-600 hover:underline mb-4 inline-block">← Back to Orders</Link>
            <p className="text-gray-500">Order not found.</p>
        </div>;
    }

    return <div className="max-w-4xl mx-auto px-6 py-8">
        <Link to="/orders" className="text-blue-600 hover:underline mb-4 inline-block">← Back to Orders</Link>
        
        <h1 className="text-3xl font-bold text-gray-900 mb-6">Order Details</h1>

        <div className="bg-white border border-gray-200 rounded-xl p-6 mb-6">
            <div className="grid grid-cols-2 gap-4 mb-4">
                <div>
                    <div className="text-sm text-gray-500">Order ID</div>
                    <div className="font-semibold text-gray-900">{order["id"]}</div>
                </div>
                <div>
                    <div className="text-sm text-gray-500">Status</div>
                    <div className="font-semibold text-gray-900 capitalize">{order["status"]}</div>
                </div>
            </div>

            <div className="border-t border-gray-200 pt-4">
                <div className="text-sm text-gray-500 mb-2">Shipping Address</div>
                <div className="text-gray-900">
                    {order["shipping_address1"]}
                    {if order["shipping_address2"] {
                        <div>{order["shipping_address2"]}</div>
                    }}
                    <div>{str(order["shipping_city"]) + ", " + str(order["shipping_state"]) + " " + str(order["shipping_zip"])}</div>
                    <div>{order["shipping_country"]}</div>
                </div>
            </div>
        </div>

        <div className="bg-white border border-gray-200 rounded-xl p-6 mb-6">
            <h2 className="text-xl font-bold text-gray-900 mb-4">Line Items</h2>
            <div className="space-y-3">
                {if order["items"] {
                    for item in order["items"] {
                        <div key={item["id"]} className="flex justify-between items-center py-2 border-b border-gray-100 last:border-b-0">
                            <div>
                                <div className="text-sm text-gray-900">Variant ID: {item["variant_id"]}</div>
                                <div className="text-xs text-gray-500">Quantity: {str(item["quantity"])} × ${str(item["price_snapshot"])}</div>
                                {if item["returned"] {
                                    <span className="text-xs text-red-600">Returned</span>
                                }}
                            </div>
                            <div className="font-semibold text-gray-900">${str(item["subtotal"])}</div>
                        </div>
                    }
                } else {
                    <p className="text-gray-500 text-sm">No items.</p>
                }}
            </div>
            <div className="border-t border-gray-300 mt-4 pt-4 flex justify-between items-center">
                <div className="text-lg font-bold text-gray-900">Total</div>
                <div className="text-lg font-bold text-gray-900">${str(order["total"])}</div>
            </div>
        </div>

        <div className="bg-white border border-gray-200 rounded-xl p-6 mb-6">
            <h2 className="text-xl font-bold text-gray-900 mb-4">Payments</h2>
            <div className="space-y-2">
                {if order["payments"] {
                    for payment in order["payments"] {
                        <div key={payment["id"]} className="flex justify-between items-center py-2 border-b border-gray-100 last:border-b-0">
                            <div>
                                <div className="text-sm text-gray-900 capitalize">{payment["transaction_type"]}</div>
                                <div className="text-xs text-gray-500">{payment["created_at"]}</div>
                            </div>
                            <div className="font-semibold text-gray-900">${str(payment["amount"])}</div>
                        </div>
                    }
                } else {
                    <p className="text-gray-500 text-sm">No payments.</p>
                }}
            </div>
        </div>

        {if order["status"] == "pending" {
            <button
                onClick={lambda (e: MouseEvent) { do_cancel(); }}
                className="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700"
            >
                Cancel Order
            </button>
        }}
    </div>;
}
