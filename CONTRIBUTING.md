# Contributing to GKE Advanced Demo

Thank you for your interest in contributing to this project! This document provides guidelines and instructions for contributing.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone <your-fork-url>`
3. Create a branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test your changes
6. Submit a pull request

## Development Guidelines

### Code Style

- **Shell Scripts**: Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- **Terraform**: Use `terraform fmt` to format code
- **Python**: Follow PEP 8 style guide
- **YAML**: Use 2 spaces for indentation

### Testing

Before submitting a PR, ensure:

1. All tests pass: `make test`
2. Terraform validates: `terraform validate`
3. Helm chart lints: `helm lint`
4. Docker image builds: `make build`

### Commit Messages

Use clear, descriptive commit messages:

```
feat: Add VPA support to Helm chart
fix: Correct network policy egress rules
docs: Update README with new features
test: Add test for workload identity
```

### Pull Request Process

1. Update documentation if needed
2. Add tests for new features
3. Ensure all CI checks pass
4. Request review from maintainers

## Areas for Contribution

### New Features

- Additional GKE features demonstration
- More comprehensive test scripts
- Additional security configurations
- Monitoring and observability improvements

### Documentation

- Tutorials and guides
- Architecture diagrams
- Troubleshooting guides
- Best practices documentation

### Testing

- Additional test scenarios
- Integration tests
- Performance tests
- Security tests

## Questions?

Open an issue for questions or discussions about contributions.

