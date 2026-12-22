using System;
using System.Security.Cryptography;
using System.Text;

namespace CapaNegocios
{
    internal static class PasswordHasher
    {
        internal const string CurrentAlgorithm = "PBKDF2-HMAC-SHA256";
        internal const int CurrentIterations = 600000;
        private const int HashLength = 32;
        private const int MinimumIterations = 100000;
        private const int MaximumIterations = 2000000;

        internal static bool Verify(string password, byte[] expectedHash, byte[] salt, string algorithm, int iterations)
        {
            if (password == null || expectedHash == null || salt == null || expectedHash.Length != HashLength || salt.Length < 16)
            {
                return false;
            }

            byte[] calculatedHash;
            if (string.Equals(algorithm, CurrentAlgorithm, StringComparison.Ordinal))
            {
                if (iterations < MinimumIterations || iterations > MaximumIterations)
                {
                    return false;
                }

                calculatedHash = Derive(password, salt, iterations);
            }
            else if (string.Equals(algorithm, "SHA2-256", StringComparison.Ordinal))
            {
                calculatedHash = DeriveLegacyHash(password, salt);
            }
            else if (string.Equals(algorithm, "SHA2-256-UTF8-SALT", StringComparison.Ordinal))
            {
                calculatedHash = DeriveEvangelicaHash(password, salt);
            }
            else
            {
                return false;
            }

            try
            {
                return FixedTimeEquals(calculatedHash, expectedHash);
            }
            finally
            {
                Array.Clear(calculatedHash, 0, calculatedHash.Length);
            }
        }

        internal static byte[] Derive(string password, byte[] salt, int iterations)
        {
            if (password == null)
            {
                throw new ArgumentNullException(nameof(password));
            }

            if (salt == null || salt.Length < 16)
            {
                throw new ArgumentException("La sal debe tener al menos 16 bytes.", nameof(salt));
            }

            if (iterations < MinimumIterations || iterations > MaximumIterations)
            {
                throw new ArgumentOutOfRangeException(nameof(iterations));
            }

            using (Rfc2898DeriveBytes deriveBytes = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
            {
                return deriveBytes.GetBytes(HashLength);
            }
        }

        internal static byte[] CreateSalt()
        {
            byte[] salt = new byte[32];
            using (RandomNumberGenerator random = RandomNumberGenerator.Create())
            {
                random.GetBytes(salt);
            }

            return salt;
        }

        internal static bool NeedsUpgrade(string algorithm, int iterations)
        {
            return NeedsUpgrade(algorithm, iterations, CurrentIterations);
        }

        internal static bool NeedsUpgrade(string algorithm, int iterations, int minimumIterations)
        {
            return !string.Equals(algorithm, CurrentAlgorithm, StringComparison.Ordinal)
                || iterations < minimumIterations;
        }

        internal static void PerformDummyVerification(string password)
        {
            PerformDummyVerification(password, CurrentIterations);
        }

        internal static void PerformDummyVerification(string password, int iterations)
        {
            if (iterations <= 0 || iterations > MaximumIterations)
                throw new ArgumentOutOfRangeException(nameof(iterations));
            byte[] salt = new byte[32];
            byte[] hash;
            using (Rfc2898DeriveBytes deriveBytes = new Rfc2898DeriveBytes(password ?? string.Empty, salt, iterations, HashAlgorithmName.SHA256))
                hash = deriveBytes.GetBytes(HashLength);
            Array.Clear(hash, 0, hash.Length);
            Array.Clear(salt, 0, salt.Length);
        }

        private static byte[] DeriveLegacyHash(string password, byte[] salt)
        {
            byte[] passwordBytes = Encoding.Unicode.GetBytes(password);
            byte[] input = new byte[passwordBytes.Length + salt.Length];
            Buffer.BlockCopy(passwordBytes, 0, input, 0, passwordBytes.Length);
            Buffer.BlockCopy(salt, 0, input, passwordBytes.Length, salt.Length);

            try
            {
                using (SHA256 sha256 = SHA256.Create())
                {
                    return sha256.ComputeHash(input);
                }
            }
            finally
            {
                Array.Clear(passwordBytes, 0, passwordBytes.Length);
                Array.Clear(input, 0, input.Length);
            }
        }

        private static byte[] DeriveEvangelicaHash(string password, byte[] salt)
        {
            byte[] passwordBytes = Encoding.UTF8.GetBytes(password);
            byte[] input = new byte[passwordBytes.Length + salt.Length];
            Buffer.BlockCopy(passwordBytes, 0, input, 0, passwordBytes.Length);
            Buffer.BlockCopy(salt, 0, input, passwordBytes.Length, salt.Length);

            try
            {
                using (SHA256 sha256 = SHA256.Create())
                {
                    return sha256.ComputeHash(input);
                }
            }
            finally
            {
                Array.Clear(passwordBytes, 0, passwordBytes.Length);
                Array.Clear(input, 0, input.Length);
            }
        }

        private static bool FixedTimeEquals(byte[] left, byte[] right)
        {
            if (left == null || right == null || left.Length != right.Length)
            {
                return false;
            }

            int difference = 0;
            for (int i = 0; i < left.Length; i++)
            {
                difference |= left[i] ^ right[i];
            }

            return difference == 0;
        }
    }
}
