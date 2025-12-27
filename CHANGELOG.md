## 0.0.2

* Added `NetworkInfo` abstraction and `NetworkInfoImpl` for connectivity monitoring.
* Integrated `InternetConnectionChecker` into the dependency injection container.
* Refactored `NetworkRequestRetrier` and `NetworkInterceptor` to use `NetworkInfo` for better architectural separation.
* Exposed `NetworkInfo` in the public API for consumer status tracking.
* Added unit tests for network status monitoring.

## 0.0.1

* Initial release of the shared package with networking, storage, and routing utilities.
