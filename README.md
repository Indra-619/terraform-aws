# ☁️ Terraform AWS Infrastructure

![Terraform Version](https://img.shields.io/badge/Terraform-%3E%3D1.0.0-623CE4?logo=terraform)
![AWS Provider](https://img.shields.io/badge/AWS%20Provider-%3E%3D5.0-232F3E?logo=amazon-aws)
![Maintenance](https://img.shields.io/badge/Maintained%3F-yes-green.svg)

This repository contains **production-ready Terraform configurations** for managing AWS infrastructure. It follows industry best practices for modularity, security, and standardization.

## 🚀 Features

- **Modular Architecture**: Reusable modules for consistent resource validation.
- **Standardized Tagging**: Automated tagging strategy for cost allocation and tracking.
- **Security First**: Default-deny security groups and encrypted storage.
- **Documentation**: Comprehensive guides for setup, contribution, and standards.

## 📂 Project Structure

```bash
terraform-aws/
├── docs/               # 📖 Detailed documentation
├── modules/            # 🧩 Reusable Terraform modules
│   └── vm/             #    - VM specific logical unit
├── main.tf             # ⚡ Root module entry point
├── variables.tf        # 📥 Input variables
├── outputs.tf          # 📤 Output values
└── provider.tf         # ☁️ Provider & backend config
```

## 🏃 Quick Start

1.  **Prerequisites**: Ensure Terraform and AWS CLI are installed.
2.  **Setup**: Follow the [Setup Guide](docs/SETUP.md) to configure your environment.
3.  **Deploy**:
    ```bash
    terraform init
    terraform plan
    terraform apply
    ```

## 📚 Documentation

Detailed documentation is available in the `docs/` directory:

- [**Setup Guide**](docs/SETUP.md): Installation and configuration steps.
- [**Contributing Guide**](docs/CONTRIBUTING.md): How to contribute to this project.
- [**Standardization Guide**](docs/STANDARDIZATION.md): Naming conventions and coding standards.

## 🤝 Contributing

Contributions are welcome! Please read our [Contributing Guide](docs/CONTRIBUTING.md) to get started.

## 📄 License

This project is licensed under the MIT License.
