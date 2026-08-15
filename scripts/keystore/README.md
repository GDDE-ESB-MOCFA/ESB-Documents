# Keystore & Secret Key Generation Scripts

Bash utilities for generating a BCFKS keystore containing an EC signing key pair (for JWT `SHA512withECDSA`) and an AES secret key entry (used with an IV for token payload encryption, not HMAC).

---

## Scripts

### `random-string.sh`

Generates a cryptographically random alphanumeric string of a given length using `openssl rand`.

**Usage**

```bash
./random-string.sh <length>
```

**Example**

```bash
./random-string.sh 32
# → e.g. aB3xQ7mZkL9rYwN2pT5vC8sU1dF4gH6j
```

**Requirements**

- `openssl`

---

### `generate-keystore.sh`

Generates a BCFKS keystore containing two entries:

| Entry | Type | Algorithm |
|---|---|---|
| `ACCESS_TOKEN_SIGNING_KEY_ENTRY` | EC key pair + self-signed cert | `secp521r1` / `SHA512withECDSA` |
| `ACCESS_TOKEN_SECRET_KEY_ENTRY` | Secret (AES) key | AES-128 |

**Requirements**

- `openssl`
- Java `keytool`
- [BouncyCastle provider jar](https://www.bouncycastle.org/latest_releases.html) (`bcprov-jdk18on.jar`)
```
curl -L -o bcprov-jdk18on.jar \
https://repo1.maven.org/maven2/org/bouncycastle/bcprov-jdk18on/1.82/bcprov-jdk18on-1.82.jar
```

**Environment Variables**

| Variable | Required | Description |
|---|---|---|
| `ACCESS_TOKEN_SIGNING_KEY_ENTRY` | ✅ | Alias for the EC signing key entry |
| `ACCESS_TOKEN_SIGNING_KEY_PASSWORD` | ✅ | Password protecting the signing key entry |
| `ACCESS_TOKEN_SECRET_KEY_ENTRY` | ✅ | Alias for the AES secret key entry |
| `ACCESS_TOKEN_SECRET_KEY_PASSWORD` | ✅ | Password protecting the secret key entry |
| `KEYSTORE_FILE` | ✅ | Output path for the keystore file |
| `KEYSTORE_PASSWORD` | ✅ | Keystore store password |
| `BC_JAR` | ❌ | Path to BouncyCastle jar (default: `./bcprov-jdk18on.jar`) |

**Usage**

```bash
export ACCESS_TOKEN_SIGNING_KEY_ENTRY="jwt-ec-key"
export ACCESS_TOKEN_SIGNING_KEY_PASSWORD="$(./random-string.sh 32)"
export ACCESS_TOKEN_SECRET_KEY_ENTRY="jwt-secret-key"
export ACCESS_TOKEN_SECRET_KEY_PASSWORD="$(./random-string.sh 32)"
export KEYSTORE_FILE="./jwt.keystore"
export KEYSTORE_PASSWORD="$(./random-string.sh 32)"
# Optional:
export BC_JAR="./bcprov-jdk18on.jar"

./generate-keystore.sh
```

---

## What It Produces

A single BCFKS keystore file at `$KEYSTORE_FILE` containing:

- An EC private key + self-signed X.509 certificate (valid 10 years, CN=`jwt-signing`) used for JWT signing via `SHA512withECDSA`
- An AES-128 secret key entry, used with an IV for token payload encryption/decryption (not HMAC)

The BCFKS store type is required because standard JKS/PKCS12 keystores do not support secret key (`SecretKeyEntry`) storage natively — BouncyCastle provides this capability.

---

## Spring Boot Integration

Load the keystore in your `application.yml`:

```yaml
app:
  security:
    keystore:
      path: classpath:jwt.keystore         # or file:/path/to/jwt.keystore
      password: ${KEYSTORE_PASSWORD}
      store-type: BCFKS
      signing-key:
        entry: ${ACCESS_TOKEN_SIGNING_KEY_ENTRY}
        password: ${ACCESS_TOKEN_SIGNING_KEY_PASSWORD}
      secret-key:
        entry: ${ACCESS_TOKEN_SECRET_KEY_ENTRY}
        password: ${ACCESS_TOKEN_SECRET_KEY_PASSWORD}
```

Add the BouncyCastle dependency:

```xml
<dependency>
  <groupId>org.bouncycastle</groupId>
  <artifactId>bcprov-jdk18on</artifactId>
  <version>1.78.1</version>
</dependency>
```