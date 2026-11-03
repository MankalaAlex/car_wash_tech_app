# Customer Phone Number in This App

## Summary

This technician app does not currently collect or display the customer phone number in the frontend.

From the codebase, the booking/customer models only include:

- `customer_id`
- `customer_name`
- booking details such as service, car, date, status, etc.

There is no field like:

- `customer_phone`
- `phone_number`
- `mobile_number`
- `customer_mobile`

in the booking models used by the app.

---

## Evidence from the code

### Booking model

See: `lib/app/models/technician_model/booking_model.dart`

The model contains:

```dart
final String customerId;
final String customerName;
```

and parses:

```dart
customerId: json["customer_id"]?.toString() ?? "",
customerName: json["customer_name"] ?? "",
```

It does not parse any phone field.

### History model

See: `lib/app/models/bookings/history_model.dart`

It also contains:

```dart
final String customerId;
final String customerName;
```

and parses:

```dart
customerId: json["customer_id"]?.toString() ?? "",
customerName: json["customer_name"] ?? "",
```

Again, no phone number is included.

---

## API endpoints in this app

See: `lib/app/services/endpoints.dart`

The app calls employee-specific booking endpoints such as:

- `employee/login`
- `employee/bookings/pending`
- `employee/bookings/history`
- `employee/bookings/accept`
- `employee/bookings/reject`
- `employee/bookings/complete`
- `employee/bookings/start`
- `employee/bookings/arrived`

These are related to technician workflow and booking tasks, not customer contact retrieval.

---

## What this means

The frontend app is designed to show:

- customer name
- customer location
- booking status
- service info
- vehicle info

But not customer phone number.

So, if the business requirement is to show the customer phone number, it must come from a different backend source or a backend response field that is currently not being used by this app.

---

## Where the phone number would normally come from

The usual source would be one of these:

1. A customer profile API
   - Example: `GET /customers/{id}`
   - Example: `GET /users/{id}`

2. A booking API response extended with a field like:

```json
{
  "customer_id": 123,
  "customer_name": "John",
  "customer_phone": "+966500000000"
}
```

3. A dedicated contact API
   - Example: `GET /booking/{id}/customer-contact`

---

## Important note

The phone number validation code in this app is only for validation, not for fetching actual customer data. For example:

- `lib/app/helpers/form_validations_helper.dart`

This includes generic mobile validation logic, but it does not connect to a customer API.

---

## Conclusion

This app currently does not fetch the customer phone number from any existing API in the frontend code.

To implement it, the backend must either:

- return `customer_phone` in the booking response, or
- provide a customer details API that the app can call using `customer_id`.

This is the likely source to add the feature cleanly.
