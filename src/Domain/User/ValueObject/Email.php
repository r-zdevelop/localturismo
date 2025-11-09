<?php

declare(strict_types=1);

namespace LocalTurismo\Domain\User\ValueObject;

use Ramsey\Uuid\Uuid;
use Ramsey\Uuid\UuidInterface;


/**
 * Email Value Object
 * 
 * Validates and normalizes email addresses
 */
final class Email
{
    private string $value;

    private function __construct(string $value)
    {
        $this->value = $value;
    }

    public static function fromString(string $email): self
    {
        $normalized = self::normalize($email);

        if (!self::isValid($normalized)) {
            throw new \InvalidArgumentException("Invalid email format: {$email}");
        }

        return new self($normalized);
    }

    public function toString(): string
    {
        return $this->value;
    }

    public function equals(Email $other): bool
    {
        return $this->value === $other->value;
    }

    private static function normalize(string $email): string
    {
        return strtolower(trim($email));
    }

    private static function isValid(string $email): bool
    {
        return filter_var($email, FILTER_VALIDATE_EMAIL) !== false;
    }

    public function __toString(): string
    {
        return $this->value;
    }
}
