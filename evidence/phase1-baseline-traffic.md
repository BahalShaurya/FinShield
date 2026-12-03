# Phase 1 baseline traffic

Recorded 2026-12-03T19:10:33Z against http://127.0.0.1:8888. Passwords and JWTs are redacted.

## User A: signup
`POST /identity/api/auth/signup` -> **200**

Request body: `{"name": "FinShield User A", "email": "usera@finshield.test", "number": "9000000000", "password": "<REDACTED>"}`

```
{"message":"User registered successfully! Please Login.","status":200}
```

## User A: login
`POST /identity/api/auth/login` -> **200**

Request body: `{"email": "usera@finshield.test", "password": "<REDACTED>"}`

```
{"token":"<JWT-REDACTED>","type":"Bearer","message":"Login successful","mfaRequired":false}
```

## User A: /identity/api/v2/user/dashboard
`GET /identity/api/v2/user/dashboard` -> **200**

Request body: ``

```
{"id":8,"name":"FinShield User A","email":"usera@finshield.test","number":"9000000000","picture_url":null,"video_url":null,"video_name":null,"available_credit":100.0,"video_id":0,"role":"ROLE_USER"}
```

## User A: /identity/api/v2/vehicle/vehicles
`GET /identity/api/v2/vehicle/vehicles` -> **200**

Request body: ``

```
[]
```

## User A: /community/api/v2/community/posts/recent
`GET /community/api/v2/community/posts/recent` -> **200**

Request body: ``

```
{"posts":[{"id":"juGYTMLiK6N4tSRmfjdiVa","title":"Title 3","content":"Hello world 3","author":{"nickname":"Robot","email":"robot001@example.com","vehicleid":"4bae9968-ec7f-4de3-a3a0-ba1b2ab5e5e5","profile_pic_url":"","created_at":"2026-11-30T04:25:10.306Z"},"comments":[],"authorid":3,"CreatedAt":"2026-11-30T04:25:10.306Z"},{"id":"6oGegjU67SSMZ2QQJcTaK9","title":"Title 2","content":"Hello world 2","author":{"nickname":"Pogba","email":"pogba006@example.com","vehicleid":"cd515c12-0fc1-48ae-8b61-9230b70a845b","profile_pic_url":"","created_at":"2026-11-30T04:25:10.303Z"},"comments":[],"authorid":2,"CreatedAt":"2026-11-30T04:25:10.303Z"},{"id":"uTkF4y4GG4ERoRZMDXW8u3","title":"Title 1","content":"Hello world 1","author":{"nickname":"Adam","email":"adam007@example.com","vehicleid":"f89b5f21-7829-45cb-a650-299a61090378","profile_pic_url":"","created_at":"2026-11-30T04:25:10.276Z"},"comments":[],"authorid":1,"CreatedAt":"2026-11-30T04:25:10.276Z"}],"next_offset":null,"previous_offset":null,"total":3}

```

## User A: /workshop/api/shop/products
`GET /workshop/api/shop/products` -> **200**

Request body: ``

```
{"products":[{"id":2,"name":"Wheel","price":"10.00","image_url":"images/wheel.svg"},{"id":1,"name":"Seat","price":"10.00","image_url":"images/seat.svg"}],"credit":100.0,"next_offset":null,"previous_offset":null,"count":2}
```

## User A: /workshop/api/shop/orders/all
`GET /workshop/api/shop/orders/all` -> **200**

Request body: ``

```
{"orders":[],"next_offset":null,"previous_offset":null,"count":0}
```

## User B: signup
`POST /identity/api/auth/signup` -> **200**

Request body: `{"name": "FinShield User B", "email": "userb@finshield.test", "number": "9000000011", "password": "<REDACTED>"}`

```
{"message":"User registered successfully! Please Login.","status":200}
```

## User B: login
`POST /identity/api/auth/login` -> **200**

Request body: `{"email": "userb@finshield.test", "password": "<REDACTED>"}`

```
{"token":"<JWT-REDACTED>","type":"Bearer","message":"Login successful","mfaRequired":false}
```

## User B: /identity/api/v2/user/dashboard
`GET /identity/api/v2/user/dashboard` -> **200**

Request body: ``

```
{"id":9,"name":"FinShield User B","email":"userb@finshield.test","number":"9000000011","picture_url":null,"video_url":null,"video_name":null,"available_credit":100.0,"video_id":0,"role":"ROLE_USER"}
```

## User B: /identity/api/v2/vehicle/vehicles
`GET /identity/api/v2/vehicle/vehicles` -> **200**

Request body: ``

```
[]
```

## User B: /community/api/v2/community/posts/recent
`GET /community/api/v2/community/posts/recent` -> **200**

Request body: ``

```
{"posts":[{"id":"juGYTMLiK6N4tSRmfjdiVa","title":"Title 3","content":"Hello world 3","author":{"nickname":"Robot","email":"robot001@example.com","vehicleid":"4bae9968-ec7f-4de3-a3a0-ba1b2ab5e5e5","profile_pic_url":"","created_at":"2026-11-30T04:25:10.306Z"},"comments":[],"authorid":3,"CreatedAt":"2026-11-30T04:25:10.306Z"},{"id":"6oGegjU67SSMZ2QQJcTaK9","title":"Title 2","content":"Hello world 2","author":{"nickname":"Pogba","email":"pogba006@example.com","vehicleid":"cd515c12-0fc1-48ae-8b61-9230b70a845b","profile_pic_url":"","created_at":"2026-11-30T04:25:10.303Z"},"comments":[],"authorid":2,"CreatedAt":"2026-11-30T04:25:10.303Z"},{"id":"uTkF4y4GG4ERoRZMDXW8u3","title":"Title 1","content":"Hello world 1","author":{"nickname":"Adam","email":"adam007@example.com","vehicleid":"f89b5f21-7829-45cb-a650-299a61090378","profile_pic_url":"","created_at":"2026-11-30T04:25:10.276Z"},"comments":[],"authorid":1,"CreatedAt":"2026-11-30T04:25:10.276Z"}],"next_offset":null,"previous_offset":null,"total":3}

```

## User B: /workshop/api/shop/products
`GET /workshop/api/shop/products` -> **200**

Request body: ``

```
{"products":[{"id":2,"name":"Wheel","price":"10.00","image_url":"images/wheel.svg"},{"id":1,"name":"Seat","price":"10.00","image_url":"images/seat.svg"}],"credit":100.0,"next_offset":null,"previous_offset":null,"count":2}
```

## User B: /workshop/api/shop/orders/all
`GET /workshop/api/shop/orders/all` -> **200**

Request body: ``

```
{"orders":[],"next_offset":null,"previous_offset":null,"count":0}
```

## No token: /identity/api/v2/user/dashboard
`GET /identity/api/v2/user/dashboard` -> **404**

Request body: ``

```
{"message":"Given Email is not registered! ","status":404}
```

## No token: /workshop/api/shop/products
`GET /workshop/api/shop/products` -> **401**

Request body: ``

```
{"message":"JWT Token required!"}
```

## No token: /community/api/v2/community/posts/recent
`GET /community/api/v2/community/posts/recent` -> **401**

Request body: ``

```
{"error":"Unauthorized"}

```

## MailHog inbox
`GET http://127.0.0.1:8025/api/v2/messages` -> **200**, 2 messages

```
(['userb@finshield.test'], ['Welcome to crAPI'])
(['usera@finshield.test'], ['Welcome to crAPI'])
```
Signup email mentions: [] (values not recorded here)

## Vehicle onboarding (legitimate flow)
User A: `POST /identity/api/v2/vehicle/add_vehicle` (VIN + pincode from email) -> **403** `{"message":"Sorry, This Vehicle is already added.","status":403}`

User A: `GET /identity/api/v2/vehicle/vehicles` -> **200** count=1 fields: `['id', 'model', 'owner', 'pincode', 'previousOwners', 'status', 'uuid', 'vehicleLocation', 'vin', 'year']`; owner: `None`

User A: `GET /identity/api/v2/vehicle/<own uuid>/location` -> **200** fields: `['carId', 'email', 'fullName', 'vehicleLocation']`

User B: `POST /identity/api/v2/vehicle/add_vehicle` (VIN + pincode from email) -> **200** `{"message":"Vehicle save successfully..","status":200}`

User B: `GET /identity/api/v2/vehicle/vehicles` -> **200** count=1 fields: `['id', 'model', 'owner', 'pincode', 'previousOwners', 'status', 'uuid', 'vehicleLocation', 'vin', 'year']`; owner: `None`

User B: `GET /identity/api/v2/vehicle/<own uuid>/location` -> **200** fields: `['carId', 'email', 'fullName', 'vehicleLocation']`

