## Overview

This PR introduces two smart contracts that humorously track subscription management behaviors on the Stacks blockchain. The system helps users monitor free trials and rationalize their subscription decisions.

## Changes

### Smart Contracts

#### 1. Free Trial Amnesia Inducer (`free-trial-amnesia-inducer.clar`)
A 272-line Clarity smart contract that manages free trial tracking and payment recording.

**Key Features:**
- Register and track free trials with duration and costs
- Automatic status transitions (active → expired → paid)
- Payment history recording
- Grace period management
- Trial reminder system
- User trial aggregation

**Public Functions:**
- `register-trial` - Create new trial entry with service details
- `mark-trial-expired` - Update trial status when period ends
- `record-payment` - Log payment transactions
- `extend-grace-period` - Add additional time before expiry
- `cancel-trial` - Mark trial as cancelled
- `send-reminder` - Record reminder notifications

**Read-Only Functions:**
- `get-trial-info` - Retrieve trial details
- `get-user-trials` - List all trials for user
- `is-trial-active` - Check if trial is still active
- `get-payment-history` - View payment records
- `calculate-total-spent` - Sum total payments
- `blocks-until-expiry` - Time remaining on trial

#### 2. Maybe I Will Use It Rationalizer (`maybe-i-will-use-it-rationalizer.clar`)
A 328-line Clarity smart contract that tracks subscription rationalizations and usage intentions.

**Key Features:**
- Create and store excuse justifications
- Track commitment levels (none/low/medium/high/delusional)
- Record usage intentions
- Service statistics aggregation
- User profile management with self-delusion scoring
- Categorized rationalizations (financial, personal growth, productivity, entertainment, health)

**Public Functions:**
- `add-rationalization` - Create new excuse with category and commitment
- `record-usage-intention` - Log intent to use service
- `mark-rationalization-used` - Track actual usage
- `update-commitment-level` - Adjust commitment rating
- `fulfill-intention` - Record whether intention was met
- `update-service-stats` - Update aggregated statistics

**Read-Only Functions:**
- `get-rationalization` - Retrieve excuse details
- `get-user-rationalizations` - List all user excuses
- `get-usage-intention` - View intention record
- `get-service-stats` - Service-wide statistics
- `get-user-profile` - User behavior profile
- `calculate-self-delusion-score` - Measure intention vs fulfillment gap

## Technical Details

### Implementation Highlights

- **No Cross-Contract Calls**: Each contract operates independently
- **Proper Error Handling**: Comprehensive error codes for all edge cases
- **Data Structures**: Efficient use of maps for lookups and lists for aggregation
- **Block Height Tracking**: Uses `burn-block-height` for timestamp approximation
- **Type Safety**: Strict typing with bounded lists and validated inputs

### Data Models

**Free Trial Contract:**
- Trial records with status tracking
- Payment history with sequential IDs
- User trial lists (max 50 per user)
- Reminder tracking system

**Rationalization Contract:**
- Rationalization records with metadata
- Usage intention tracking
- Service statistics aggregation
- User profile analytics (max 100 rationalizations per user)

### Validation

All contracts pass `clarinet check` with:
- ✔ 2 contracts validated
- Zero syntax errors
- Clean Clarity code structure
- Proper constant definitions

## Testing

The contracts can be tested using:
```bash
clarinet check
npm install
npm test
```

## Security Considerations

- Principal-based access control on all state-modifying functions
- Input validation on all public functions
- Bounded data structures prevent overflow
- No external dependencies or trait implementations

## Future Enhancements

Potential improvements:
- Add batch operations for multiple trials/rationalizations
- Implement trial reminder scheduling
- Create rationalization templates library
- Add social features for sharing excuses
- Integrate with STX payment flows

## Files Modified

- `contracts/free-trial-amnesia-inducer.clar` (new)
- `contracts/maybe-i-will-use-it-rationalizer.clar` (new)
- `tests/free-trial-amnesia-inducer.test.ts` (new scaffold)
- `tests/maybe-i-will-use-it-rationalizer.test.ts` (new scaffold)
- `Clarinet.toml` (updated with contract references)

## Checklist

- [x] Contracts pass clarinet check
- [x] All functions properly documented
- [x] Error handling implemented
- [x] No cross-contract dependencies
- [x] Clean code structure
- [x] Proper constant definitions
- [x] Type-safe data structures
