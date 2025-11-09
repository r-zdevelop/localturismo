<?php

declare(strict_types=1);

namespace LocalTurismo\Domain\User\Entity;

use LocalTurismo\Domain\User\ValueObject\UserId;
use LocalTurismo\Domain\User\ValueObject\Email;
use LocalTurismo\Domain\User\ValueObject\Location;
use DateTimeImmutable;

/**
 * User Entity - Aggregate Root
 * 
 * Represents a user in the local tourism social network.
 * Encapsulates user identity, authentication, and location data.
 */
final class User
{
    private UserId $id;
    private Email $email;
    private string $passwordHash;
    private string $username;
    private string $fullName;
    private ?string $bio;
    private ?string $avatarUrl;
    private Location $location;
    private string $city;
    private bool $isActive;
    private ?DateTimeImmutable $emailVerifiedAt;
    private DateTimeImmutable $createdAt;
    private DateTimeImmutable $updatedAt;

    private function __construct(
        UserId $id,
        Email $email,
        string $passwordHash,
        string $username,
        string $fullName,
        Location $location,
        string $city
    ) {
        $this->id = $id;
        $this->email = $email;
        $this->passwordHash = $passwordHash;
        $this->username = $username;
        $this->fullName = $fullName;
        $this->location = $location;
        $this->city = $city;
        $this->isActive = true;
        $this->bio = null;
        $this->avatarUrl = null;
        $this->emailVerifiedAt = null;
        $this->createdAt = new DateTimeImmutable();
        $this->updatedAt = new DateTimeImmutable();
    }

    /**
     * Factory method: Create a new user
     */
    public static function create(
        UserId $id,
        Email $email,
        string $passwordHash,
        string $username,
        string $fullName,
        Location $location,
        string $city
    ): self {
        self::validateUsername($username);
        self::validateFullName($fullName);

        return new self($id, $email, $passwordHash, $username, $fullName, $location, $city);
    }

    /**
     * Reconstitute user from persistence (repository)
     */
    public static function fromPersistence(
        string $id,
        string $email,
        string $passwordHash,
        string $username,
        string $fullName,
        float $latitude,
        float $longitude,
        string $city,
        bool $isActive,
        ?string $bio,
        ?string $avatarUrl,
        ?string $emailVerifiedAt,
        string $createdAt,
        string $updatedAt
    ): self {
        $user = new self(
            UserId::fromString($id),
            Email::fromString($email),
            $passwordHash,
            $username,
            $fullName,
            Location::fromCoordinates($latitude, $longitude),
            $city
        );

        $user->isActive = $isActive;
        $user->bio = $bio;
        $user->avatarUrl = $avatarUrl;
        $user->emailVerifiedAt = $emailVerifiedAt ? new DateTimeImmutable($emailVerifiedAt) : null;
        $user->createdAt = new DateTimeImmutable($createdAt);
        $user->updatedAt = new DateTimeImmutable($updatedAt);

        return $user;
    }

    // Getters
    public function id(): UserId
    {
        return $this->id;
    }

    public function email(): Email
    {
        return $this->email;
    }

    public function passwordHash(): string
    {
        return $this->passwordHash;
    }

    public function username(): string
    {
        return $this->username;
    }

    public function fullName(): string
    {
        return $this->fullName;
    }

    public function location(): Location
    {
        return $this->location;
    }

    public function city(): string
    {
        return $this->city;
    }

    public function bio(): ?string
    {
        return $this->bio;
    }

    public function avatarUrl(): ?string
    {
        return $this->avatarUrl;
    }

    public function isActive(): bool
    {
        return $this->isActive;
    }

    public function isEmailVerified(): bool
    {
        return $this->emailVerifiedAt !== null;
    }

    // Business logic methods
    public function updateProfile(string $fullName, string $bio): void
    {
        self::validateFullName($fullName);

        if (strlen($bio) > 500) {
            throw new \DomainException('Bio cannot exceed 500 characters');
        }

        $this->fullName = $fullName;
        $this->bio = $bio;
        $this->updatedAt = new DateTimeImmutable();
    }

    public function updateLocation(Location $location, string $city): void
    {
        $this->location = $location;
        $this->city = $city;
        $this->updatedAt = new DateTimeImmutable();
    }

    public function changePassword(string $newPasswordHash): void
    {
        $this->passwordHash = $newPasswordHash;
        $this->updatedAt = new DateTimeImmutable();
    }

    public function verifyEmail(): void
    {
        if ($this->isEmailVerified()) {
            throw new \DomainException('Email already verified');
        }

        $this->emailVerifiedAt = new DateTimeImmutable();
        $this->updatedAt = new DateTimeImmutable();
    }

    public function deactivate(): void
    {
        $this->isActive = false;
        $this->updatedAt = new DateTimeImmutable();
    }

    public function reactivate(): void
    {
        $this->isActive = true;
        $this->updatedAt = new DateTimeImmutable();
    }

    public function setAvatar(string $avatarUrl): void
    {
        $this->avatarUrl = $avatarUrl;
        $this->updatedAt = new DateTimeImmutable();
    }

    /**
     * Calculate distance to another user (in kilometers)
     */
    public function distanceTo(User $otherUser): float
    {
        return $this->location->distanceTo($otherUser->location());
    }

    // Validation methods
    private static function validateUsername(string $username): void
    {
        if (strlen($username) < 3 || strlen($username) > 50) {
            throw new \DomainException('Username must be between 3 and 50 characters');
        }

        if (!preg_match('/^[a-zA-Z0-9_]+$/', $username)) {
            throw new \DomainException('Username can only contain letters, numbers, and underscores');
        }
    }

    private static function validateFullName(string $fullName): void
    {
        if (strlen($fullName) < 2 || strlen($fullName) > 100) {
            throw new \DomainException('Full name must be between 2 and 100 characters');
        }
    }
}
