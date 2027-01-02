# Which service owns which table

One database for each service. A service never reads the tables of another one, it calls its API.
The columns are in [the ERD](database). Class names: [CONVENTIONS.md](CONVENTIONS.md).

Mappers are in `mapper/<module>/`, their SQL in `resources/mybatis/<module>/`, models in `model/<module>/`.

## julnow_auth (auth-service)

| Table | Migration | Module | Model | Mapper |
|---|---|---|---|---|
| users | V1, V3, V14 | user | User | UserMapper, AdminUserMapper |
| admin_roles, admin_role_permissions | V2 | user | AdminRole, Permission | AdminRoleMapper |
| otp_codes | V4 | auth | OtpCode | OtpCodeMapper |
| refresh_tokens | V5 | auth | - | RefreshTokenMapper |
| plans | V6 | subscription | Plan | PlanMapper |
| subscriptions | V7 | subscription | Subscription | SubscriptionMapper |
| invoices | V8 | payment | Invoice | InvoiceMapper |
| audit_logs | V9 | audit | AuditAction, AuditTargetType | AuditLogMapper |
| reports | V10 | user | - | AdminUserMapper (only counts) |
| payment_methods | V13 | payment | PaymentMethod | PaymentMethodMapper |
| payments | V13 | payment | Payment | PaymentMapper |
| outbox | V13 | outbox | OutboxEmail | OutboxMapper |

AdminUserMapper also reads plans, subscriptions and invoices for the Users page.

## julnow_listing (listing-service)

| Table | Migration | Module | Model | Mapper |
|---|---|---|---|---|
| categories, category_translations | V2 | category | Category | CategoryMapper |
| subcategories, subcategory_translations | V2 | category | Subcategory | CategoryMapper |
| listings | V3, V6 | listing | ListingDetail, MyListing, AdminListingDetail | ListingMapper, OwnerListingMapper, AdminListingMapper, OwnerPlanMapper |
| property_details | V3 | listing | PropertyDetails | the listing mappers |
| vehicle_details | V3 | listing | VehicleDetails | the listing mappers |
| listing_photos | V3 | listing | ListingPhoto | ListingPhotoMapper |
| listing_flags | V4 | listing | ListingFlag | AdminListingMapper, ModerationMapper |
| moderation_logs | V4 | listing | ModerationLog | ModerationMapper |
| wishlists | V5 | wishlist | - | WishlistMapper |

`listings.owner_id` and `wishlists.user_id` are ids of `users` in julnow_auth, without a foreign key.

## julnow_booking (booking-service)

| Table | Migration | Module | Model | Mapper |
|---|---|---|---|---|
| bookings | V2 | booking | Booking | BookingMapper |

The listing, the owner and the guest are ids from the other services. The title and the price are copied into the booking.

## Look into a database

`DB_PASSWORD` is the password of your local Postgres ([SETUP.md](SETUP.md)). Set it only in your terminal, never in a file:

```powershell
$env:DB_PASSWORD = '<your password>'
.\scripts\db-shell.ps1 auth                                  # or listing, booking. \q closes it
.\scripts\db-shell.ps1 listing -Sql "select count(*) from listings"
```

Change data only with a migration or the API, not by hand.
