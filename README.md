# Paradigm.WindowsAppSDK

A framework that provides base classes for WindowsAppSDK applications using WinUI interfaces.

## Documentation

Comprehensive documentation for the Paradigm.WindowsAppSDK framework is available in the [docs folder](./docs/README.md). The documentation covers:

| Component                                                    | Description                                            |
| ------------------------------------------------------------ | ------------------------------------------------------ |
| [Interfaces](./docs/interfaces.md)                           | Core interfaces used throughout the framework          |
| [Application Information](./docs/application-information.md) | Service to access application metadata                 |
| [Configuration](./docs/configuration.md)                     | Services for application configuration management      |
| [Dialog](./docs/dialog.md)                                   | Dialog service for managing application dialogs        |
| [File Storage](./docs/file-storage.md)                       | Service for file system operations                     |
| [Localization](./docs/localization.md)                       | Localization services for multi-language support       |
| [Local Settings](./docs/local-settings.md)                   | Services for managing application settings             |
| [Logging](./docs/logging.md)                                 | Logging services for application diagnostics           |
| [Message Bus](./docs/message-bus.md)                         | Message bus for loosely coupled communication          |
| [Navigation](./docs/navigation.md)                           | Navigation service for managing application navigation |
| [Telemetry](./docs/telemetry.md)                             | Telemetry service for collecting application metrics   |
| [ViewModels](./docs/viewmodels.md)                           | Base classes for implementing the MVVM pattern         |
| [XAML](./docs/xaml.md)                                       | XAML helpers, converters, and extensions               |

## Nuget Packages

| Library                 | Nuget                                                                                                                                                                                         | Install                                                                  |
| ----------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| Application Information | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.ApplicationInformation.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.ApplicationInformation/) | `Install-Package Paradigm.WindowsAppSDK.Services.ApplicationInformation` |
| Dialog                  | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Dialog.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Dialog/)                                 | `Install-Package Paradigm.WindowsAppSDK.Services.Dialog`                 |
| File Storage            | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.FileStorage.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.FileStorage/)                       | `Install-Package Paradigm.WindowsAppSDK.Services.FileStorage`            |
| Interfaces              | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Interfaces.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Interfaces/)                         | `Install-Package Paradigm.WindowsAppSDK.Services.Interfaces`             |
| Configuration           | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Configuration.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Configuration/)                   | `Install-Package Paradigm.WindowsAppSDK.Services.Configuration`          |
| Localization            | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Localization.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Localization/)                     | `Install-Package Paradigm.WindowsAppSDK.Services.Localization`           |
| Local Settings          | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.LocalSettings.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.LocalSettings/)                   | `Install-Package Paradigm.WindowsAppSDK.Services.LocalSettings`          |
| Logging                 | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Logging.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Logging/)                               | `Install-Package Paradigm.WindowsAppSDK.Services.Logging`                |
| Message Bus             | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.MessageBus.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.MessageBus/)                         | `Install-Package Paradigm.WindowsAppSDK.Services.MessageBus`             |
| Navigation              | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Navigation.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Navigation/)                         | `Install-Package Paradigm.WindowsAppSDK.Services.Navigation`             |
| Telemetry               | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Services.Telemetry.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Services.Telemetry/)                           | `Install-Package Paradigm.WindowsAppSDK.Services.Telemetry`              |
| ViewModels              | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.ViewModels.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.ViewModels/)                                           | `Install-Package Paradigm.WindowsAppSDK.ViewModels`                      |
| XAML                    | [![NuGet](https://img.shields.io/nuget/v/Paradigm.WindowsAppSDK.Xaml.svg)](https://www.nuget.org/packages/Paradigm.WindowsAppSDK.Xaml/)                                                       | `Install-Package Paradigm.WindowsAppSDK.Xaml`                            |

## Publishing NuGet packages

The [Publish NuGet packages workflow](./.github/workflows/publish.yml) runs when
you push a `v*` tag. The tagged commit must be on `main`, and the tag must match
the `<Version>` of every release library.

### One-time setup

Set the GitHub Actions secret `NUGET_USER` to the NuGet.org profile name for the
publishing account. The secret can be set on the repository or in its `release`
environment. The publish job uses GitHub OIDC to obtain a temporary API key.

Create a [NuGet.org trusted publishing policy](https://learn.microsoft.com/en-us/nuget/nuget-org/trusted-publishing)
for repository owner `MiracleDevs`, repository `Paradigm.WindowsAppSDK`, workflow
file `publish.yml`, and environment `release`. Choose the package owner and scopes
that allow publishing the release libraries.

### Release a version

1. Update `<Version>` in all release libraries. To bump from `1.6.0` to `1.6.1`,
   run `(cd build && bash ./increment.version.sh 1.6.0 1.6.1)` from the repository
   root in Bash.
2. Merge the version changes into `main`.
3. Create the release tag. If the tip of `main` is the commit you want to release,
   fetch it and tag `origin/main`.

   ```sh
   git fetch origin
   git tag v1.6.1 origin/main
   ```

   To tag a specific commit on `main`, use its SHA.

   ```sh
   git tag v1.6.1 RELEASE_COMMIT_SHA
   ```

4. Push the tag.

   ```sh
   git push origin v1.6.1
   ```

The workflow builds the solution on Windows in Release configuration and runs
the tests before publishing. The [package allowlist](./build/prepare-release.ps1)
limits publishing to the 13 release libraries and validates each package ID and
version. The sample app and test projects are excluded. NuGet versions that
already exist are skipped so a partially completed release can be retried.

## Change log

For the full change history, see [CHANGELOG.md](./CHANGELOG.md).
