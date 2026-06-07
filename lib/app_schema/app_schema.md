I'll provide all updated JSONs with all fixes applied — removed redundancy, added missing fields, new models included.

1. Category

{
  "id": "cat_fashion",
  "name": "Fashion",
  "description": "Clothing, footwear and accessories",
  "variantAttributes": ["color", "size"],
  "specificationFields": [
    { "key": "material",   "label": "Material",    "type": "text",   "required": true  },
    { "key": "fit",        "label": "Fit",         "type": "select", "options": ["Regular", "Slim", "Loose"], "required": true },
    { "key": "neck",       "label": "Neck Type",   "type": "select", "options": ["Round Neck", "V-Neck", "Collar"], "required": false },
    { "key": "sleeveType", "label": "Sleeve Type", "type": "select", "options": ["Half Sleeve", "Full Sleeve", "Sleeveless"], "required": false }
  ],
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "cat_mobile",
  "name": "Mobiles",
  "description": "Smartphones and accessories",
  "variantAttributes": ["color", "storage"],
  "specificationFields": [
    { "key": "processor", "label": "Processor", "type": "text", "required": true },
    { "key": "ram",       "label": "RAM",       "type": "text", "required": true },
    { "key": "battery",   "label": "Battery",   "type": "text", "required": true },
    { "key": "display",   "label": "Display",   "type": "text", "required": true }
  ],
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "cat_bakery",
  "name": "Bakery",
  "description": "Breads, biscuits and baked goods",
  "variantAttributes": ["packSize"],
  "specificationFields": [
    { "key": "shelfLife",   "label": "Shelf Life",   "type": "text",    "required": true },
    { "key": "vegetarian",  "label": "Vegetarian",   "type": "boolean", "required": true }
  ],
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
2. Brand

{
  "id": "brand_nike",
  "name": "Nike",
  "description": "Global sportswear brand",
  "logoUrl": "brands/nike.png",
  "country": "US",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "brand_apple",
  "name": "Apple",
  "description": "Consumer electronics brand",
  "logoUrl": "brands/apple.png",
  "country": "US",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "brand_britannia",
  "name": "Britannia",
  "description": "Indian FMCG food brand",
  "logoUrl": "brands/britannia.png",
  "country": "IN",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
3. Product
brandName removed (redundant), variantIds removed (query by productId), hsnCode + gstRate added


{
  "id": "prod_nike_tshirt",
  "name": "Nike Round Neck T-Shirt",
  "description": "Premium cotton round neck t-shirt by Nike",
  "categoryId": "cat_fashion",
  "brandId": "brand_nike",
  "supplierId": "sup_nike_india",
  "hsnCode": "6109",
  "gstRate": 12,
  "specifications": {
    
    "material": "Cotton",
    "fit": "Regular",
    "neck": "Round Neck",
    "sleeveType": "Half Sleeve"
  },
  "tags": ["tshirt", "nike", "cotton", "round neck"],
  "isActive": true,
  "isStoryItem": false,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "prod_iphone16",
  "name": "Apple iPhone 16",
  "description": "Latest iPhone with A18 chip",
  "categoryId": "cat_mobile",
  "brandId": "brand_apple",
  "supplierId": "sup_apple_india",
  "hsnCode": "8517",
  "gstRate": 18,
  "specifications": {
    "processor": "A18",
    "ram": "8GB",
    "battery": "4200mAh",
    "display": "6.1 inch OLED"
  },
  "tags": ["iphone", "apple", "smartphone", "5g"],
  "isActive": true,
  "isStoryItem": false,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "prod_brit_bread",
  "name": "Britannia White Bread",
  "description": "Fresh white sandwich bread",
  "categoryId": "cat_bakery",
  "brandId": "brand_britannia",
  "supplierId": "sup_britannia",
  "hsnCode": "1905",
  "gstRate": 0,
  "specifications": {
    "shelfLife": "30 Days",
    "vegetarian": true
  },
  "tags": ["bread", "britannia", "white bread", "bakery"],
  "isActive": true,
  "isStoryItem": false,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
4. Variant
pricingTiers added for wholesale, moq added, weight added for shipping, full image paths


{
  "id": "var_nike_red_m",
  "productId": "prod_nike_tshirt",
  "sku": "NIKE-RED-M",
  "attributes": {
    "color": "Red",
    "size": "M"
  },
  "imageUrls": [
    "products/prod_nike_tshirt/red_front.jpg",
    "products/prod_nike_tshirt/red_back.jpg",
    "products/prod_nike_tshirt/red_side.jpg"
  ],
  "mrp": 999,
  "price": 799,
  "pricingTiers": [
    { "minQty": 1,  "price": 799 },
    { "minQty": 10, "price": 749 },
    { "minQty": 50, "price": 699 }
  ],
  "moq": 1,
  "weight": 200,
  "weightUnit": "g",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "var_nike_blue_m",
  "productId": "prod_nike_tshirt",
  "sku": "NIKE-BLUE-M",
  "attributes": {
    "color": "Blue",
    "size": "M"
  },
  "imageUrls": [
    "products/prod_nike_tshirt/blue_front.jpg",
    "products/prod_nike_tshirt/blue_back.jpg"
  ],
  "mrp": 999,
  "price": 799,
  "pricingTiers": [
    { "minQty": 1,  "price": 799 },
    { "minQty": 10, "price": 749 },
    { "minQty": 50, "price": 699 }
  ],
  "moq": 1,
  "weight": 200,
  "weightUnit": "g",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "var_iphone_black_128",
  "productId": "prod_iphone16",
  "sku": "IPH16-BLK-128",
  "attributes": {
    "color": "Black",
    "storage": "128GB"
  },
  "imageUrls": [
    "products/prod_iphone16/black_front.jpg",
    "products/prod_iphone16/black_back.jpg"
  ],
  "mrp": 84999,
  "price": 79999,
  "pricingTiers": [
    { "minQty": 1,  "price": 79999 },
    { "minQty": 5,  "price": 77999 },
    { "minQty": 10, "price": 75999 }
  ],
  "moq": 1,
  "weight": 174,
  "weightUnit": "g",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}

{
  "id": "var_bread_400g",
  "productId": "prod_brit_bread",
  "sku": "BRD-WHT-400",
  "attributes": {
    "packSize": "400g"
  },
  "imageUrls": [
    "products/prod_brit_bread/bread_400g.jpg"
  ],
  "mrp": 48,
  "price": 42,
  "pricingTiers": [
    { "minQty": 1,   "price": 42 },
    { "minQty": 12,  "price": 39 },
    { "minQty": 48,  "price": 36 }
  ],
  "moq": 1,
  "weight": 400,
  "weightUnit": "g",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
5. Warehouse

{
  "id": "wh_delhi",
  "name": "Delhi Warehouse",
  "address": {
    "line1": "Plot 12, Sector 5",
    "city": "New Delhi",
    "state": "Delhi",
    "pincode": "110001"
  },
  "latitude": 28.6139,
  "longitude": 77.2090,
  "contactPerson": "Ravi Kumar",
  "phone": "+919876543210",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
6. Inventory
Auto-generated ID, query by warehouseId + variantId


{
  "id": "inv_auto_generated_id",
  "warehouseId": "wh_delhi",
  "variantId": "var_nike_red_m",
  "stock": 25,
  "reservedStock": 2,
  "availableStock": 23,
  "minStockAlert": 5,
  "isAvailable": true,
  "availableDeliveryTypes": ["scheduled", "express"],
  "deliveryConfig": {
    "scheduled": {
      "enabled": true,
      "cutoffTime": "14:00",
      "deliveryDays": ["monday", "wednesday", "friday"]
    },
    "express": {
      "enabled": true,
      "cutoffTime": "18:00",
      "deliveryHours": 4
    }
  },
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
7. Supplier (new)

{
  "id": "sup_nike_india",
  "name": "Nike India Pvt Ltd",
  "gstin": "07AABCN1234A1Z5",
  "phone": "+911234567890",
  "email": "supply@nikeindia.com",
  "address": {
    "line1": "Nike India HQ",
    "city": "Mumbai",
    "state": "Maharashtra",
    "pincode": "400001"
  },
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
8. User (new)

{
  "id": "usr_aasim",
  "name": "Aasim Ahmad",
  "phone": "+919876543210",
  "email": "aasim@creatorsmind.com",
  "businessName": "Creators Mind Traders",
  "gstin": "09AABCC1234A1Z3",
  "businessType": "retailer",
  "kycStatus": "verified",
  "creditLimit": 50000,
  "usedCredit": 0,
  "defaultAddressId": "addr_aasim_1",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
9. Address (new)

{
  "id": "addr_aasim_1",
  "userId": "usr_aasim",
  "label": "Office",
  "recipientName": "Aasim Ahmad",
  "phone": "+919876543210",
  "line1": "Shop 5, Market Road",
  "line2": "Near City Mall",
  "city": "Noida",
  "state": "Uttar Pradesh",
  "pincode": "201301",
  "latitude": 28.5355,
  "longitude": 77.3910,
  "isDefault": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
10. Cart (new)

{
  "id": "cart_usr_aasim",
  "userId": "usr_aasim",
  "items": [
    {
      "variantId": "var_nike_red_m",
      "productId": "prod_nike_tshirt",
      "quantity": 10,
      "priceAtAdd": 749
    },
    {
      "variantId": "var_bread_400g",
      "productId": "prod_brit_bread",
      "quantity": 48,
      "priceAtAdd": 36
    }
  ],
  "couponCode": null,
  "updatedAt": "2026-06-07T12:00:00Z"
}
11. Order (new)

{
  "id": "ord_20260607_001",
  "userId": "usr_aasim",
  "warehouseId": "wh_delhi",
  "deliveryAddressId": "addr_aasim_1",
  "status": "confirmed",
  "paymentStatus": "paid",
  "deliveryType": "scheduled",
  "scheduledDate": "2026-06-09",
  "items": [
    {
      "variantId": "var_nike_red_m",
      "productId": "prod_nike_tshirt",
      "sku": "NIKE-RED-M",
      "name": "Nike Round Neck T-Shirt - Red / M",
      "quantity": 10,
      "unitPrice": 749,
      "mrp": 999,
      "gstRate": 12,
      "gstAmount": 89.88,
      "totalPrice": 7490
    }
  ],
  "subtotal": 7490,
  "totalGst": 89.88,
  "deliveryCharge": 0,
  "discountAmount": 0,
  "couponCode": null,
  "grandTotal": 7490,
  "paymentId": "pay_razorpay_xyz123",
  "invoiceNumber": "INV-2026-00001",
  "notes": "",
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
12. Payment (new)

{
  "id": "pay_razorpay_xyz123",
  "orderId": "ord_20260607_001",
  "userId": "usr_aasim",
  "amount": 7490,
  "currency": "INR",
  "method": "upi",
  "gateway": "razorpay",
  "gatewayOrderId": "order_razorpay_abc",
  "gatewayPaymentId": "pay_razorpay_xyz123",
  "status": "captured",
  "paidAt": "2026-06-07T12:05:00Z",
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:05:00Z"
}
13. Coupon (new)

{
  "id": "coup_WELCOME10",
  "code": "WELCOME10",
  "type": "percentage",
  "value": 10,
  "maxDiscountAmount": 500,
  "minOrderAmount": 1000,
  "applicableCategories": ["cat_fashion", "cat_mobile"],
  "usageLimit": 1000,
  "usedCount": 42,
  "perUserLimit": 1,
  "validFrom": "2026-06-01T00:00:00Z",
  "validUntil": "2026-06-30T23:59:59Z",
  "isActive": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
14. Review (new)

{
  "id": "rev_usr_aasim_nike_tshirt",
  "productId": "prod_nike_tshirt",
  "variantId": "var_nike_red_m",
  "userId": "usr_aasim",
  "orderId": "ord_20260607_001",
  "rating": 4,
  "title": "Good quality",
  "body": "Fabric is good, stitching is clean. Fits true to size.",
  "imageUrls": [],
  "isVerifiedPurchase": true,
  "isApproved": true,
  "createdAt": "2026-06-07T12:00:00Z",
  "updatedAt": "2026-06-07T12:00:00Z"
}
Complete Model Map

Category
   └── defines variantAttributes + specificationFields

Brand ──────────────────┐
Supplier ───────────────┤
                        ↓
                     Product
                        ↓
                     Variant  ←── pricingTiers (wholesale)
                        ↓
                     Inventory ←── Warehouse

User ←── Address
  ↓
 Cart ←── Variant
  ↓
 Order ←── Coupon
  ↓
Payment
  ↓
Review
This is now a complete wholesale e-commerce data model — GST ready, wholesale pricing tiers included, all relationships defined, no redundant fields.