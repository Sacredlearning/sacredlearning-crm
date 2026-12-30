# Lead-to-Contact field mapping

This document describes the Lead fields read by `UTIL_SL_Contacts` and how they are used when the `LeadToContact` after-insert trigger runs. It covers fields referenced by this implementation, not every field in the Salesforce Lead schema.

The trigger passes `Trigger.New` to `UTIL_SL_Contacts.AddNewContact`. For each Lead, the class searches for a Contact whose primary or alternate email matches the Lead email. If a match is found, the first returned Contact is updated; otherwise, a Contact is inserted.

## Fields written to Contact

| Lead field | Contact field | When and how it is applied |
|---|---|---|
| `FirstName` | `FirstName` | New Contact only; copied as-is. |
| `LastName` | `LastName` | New Contact only; copied as-is. |
| `Email` | `Email` | New Contact only; copied as-is. Also used to find an existing Contact by matching `Contact.Email`, `npe01__HomeEmail__c`, `npe01__WorkEmail__c`, `npe01__AlternateEmail__c`, `Alternate_Email2__c`, `Alternate_Email3__c`, or `npe01__Preferred_Email__c`. |
| `Preferred_Name__c` | `Preferred_Name__c` | Insert: copied as-is. Update: applied only when the Lead value is not blank. |
| `Phone` | `Phone` | Insert: copied as-is. Update: when `Lead.Phone` is not blank, copied to `Contact.Phone`. |
| `Phone` | `MobilePhone` | Insert: copied to `Contact.MobilePhone` (not from `Lead.MobilePhone`). |
| `MobilePhone` | `MobilePhone` | Update: when `Lead.Phone` is not blank, `Lead.MobilePhone` is copied to `Contact.MobilePhone`. The update is gated by `Phone`, not by `MobilePhone`. |
| `Birth_Year__c` | `Birth_Year__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Gender__c` | `Gender__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Occupation__c` | `Profession__c` | Insert: copied as-is. Update: applied only when not blank. Also included in the Sacred Note detail when not blank. |
| `Unique_Skills__c` | `Unique_Skills__c` | Insert: copied as-is. No direct Contact update for an existing Contact. Also included in the Sacred Note detail when not blank. |
| `Program_Heard_Source__c` | `Source__c` | Insert: copied as-is. No direct Contact update for an existing Contact. Also included in the Sacred Note detail when not blank. |
| `About_Yourself__c` | `About_Contact__c` | Insert: copied as-is. No direct Contact update for an existing Contact. Also included in the Sacred Note detail when not blank. |
| `LeadSource` | `LeadSource` | Used as the event/form name only when `Form_Name__c` is blank; that resolved value is assigned on Contact insert. It is not assigned to an existing Contact. |
| `Form_Name__c` | `LeadSource` | If nonblank, takes precedence over `LeadSource` as the resolved event/form name assigned on Contact insert. |
| `Street` | `MailingStreet` | Insert: copied as-is. Update: copied only when nonblank and different from the current Contact value. |
| `City` | `MailingCity` | Insert: copied as-is. Update: copied only when nonblank and different from the current Contact value. |
| `State` | `MailingState` | Insert: copied as-is. Update: copied only when nonblank and different from the current Contact value. |
| `PostalCode` | `MailingPostalCode` | Insert: copied as-is. Update: copied only when nonblank and different from the current Contact value. |
| `Country` | `MailingCountry` | New Contact only; copied as-is. Existing Contacts are not updated from this field. |
| `SMSConsent__c` | `SMS_Consent__c` | Insert: copied as-is. Update: applied only when not blank. Also drives the SMS campaign subscription logic below. |
| `Description` | `Description` | New Contact only; copied as-is. Not directly copied to an existing Contact. When nonblank, also included in the Sacred Note detail. |
| `Emergency_First_Name__c` | `Emergency_First_Name__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Emergency_Last_Name__c` | `Emergency_Last_Name__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Emergency_Relationship__c` | `Emergency_Relationship__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Emergency_Email__c` | `Emergency_Email__c` | Insert: copied as-is. Update: applied only when not blank. |
| `Emergency_Phone__c` | `Emergency_Phone__c` | Insert: copied as-is. Update: applied only when not blank. |
| `IsLocalSLC__c` | `Local_Masjid__c`, `Zone__c` | When true, sets the Contact fields to the constants `SLC` and `Local`, respectively, on insert or update. False does not clear or change them. |
| `Form_Name__c` | `Last_Touch_Event__c` | Assigned directly on insert and update (not the resolved event/form fallback). |
| *(no Lead field)* | `Last_Incoming_Date__c` | Set to the current date/time on insert and update. |

Unless a row says otherwise, a field not listed for the update path is not copied to an existing Contact by `UpdateContact`.

## Lead fields used for notes or related records

| Lead field(s) | Result | Logic |
|---|---|---|
| `Occupation__c` | Sacred Note detail | Adds `Occupation: <value>` when not blank. |
| `Occupation_Detail__c` | Sacred Note detail | Adds `Occupation Detail: <value>` when not blank. |
| `Unique_Skills__c` | Sacred Note detail | Adds `Unique Skills: <value>` when not blank. |
| `Programs_Attended__c` | Sacred Note detail | Adds `Attended Programs: <value>` when not blank. |
| `Program_Heard_Source__c` | Sacred Note detail | Adds `Heard Source: <value>` when not blank. |
| `About_Yourself__c` | Sacred Note detail | Adds `About yourself: <value>` when not blank. |
| `Program_Interest__c` | Sacred Note detail | Adds `Program interest: <value>` when not blank. |
| `Description` | Sacred Note detail | Adds `Comments: <value>` when not blank. |
| `Form_Name__c`, otherwise `LeadSource` | Campaign and note context | The resolved event/form name is `Form_Name__c` when nonblank, otherwise `LeadSource`. It is used to find/create a CampaignMember for a Campaign with that name, to set note titles, and as the donation Opportunity lead source. |
| `Donation__c` | Opportunity | If greater than zero, creates an Opportunity linked to the Contact and its Account. Name is `<event name> - <contact name>` or `General - <contact name>` when the event name is blank; amount is the Lead value, stage is `Posted`, close date is today, and the Campaign is set if a matching event Campaign was found. |
| `IsRecurringDonation__c`, `Donation__c` | Contact recurring-donation fields | Only when `IsRecurringDonation__c` equals the exact string `Recurring`, sets `Auto_Deduction_Invitation_Date__c` to today and `auto_Deduction_Amount__c` to `Donation__c`. This runs for both new and matched Contacts. |

A `SacredNote__c` is created when the accumulated note detail is nonblank. Its Contact is the resolved Contact; its type value is `\r\nNotes`; its name is the resolved event/form name; and its short note is `<event name>-Notes`.

## SMS consent routing

When `SMSConsent__c` is nonblank, the class checks its text (case-insensitively unless otherwise stated) and may add the Contact to one or more Campaigns. Campaign members are created only when the named Campaign exists and a member with the matching mobile phone is not already found. New members have status `Registered` and registration date today.

| Consent text condition | Campaign membership |
|---|---|
| Contains `Update me about this program` or `Update me about all programs` | Campaign named `<resolved event name>-Twilio` |
| Contains `All Programs`, or exactly equals `Update me about all programs` | `ALL EVENTS ALERT` |
| Contains `Local Announcements` | `LOCAL ANNOUNCEMENTS` |
| Contains `Weekly Dhikr Gathering` or `Mehfil` | `Weekly Dhikr Gathering Registration-Twilio` |
| Any of the conditions above caused a subscription | Also adds to `ALL SUBSCRIBERS` |

The mobile phone supplied to these SMS helpers is `Lead.Phone`.

## Other behavior to be aware of

- Event Campaign membership uses the resolved event/form name and is deduplicated by Contact ID. A matching Campaign is returned for possible Opportunity association. If its configured participant limit is reached by the registration, an alert email is sent.
- The Contact match query checks seven email fields, but the code does not perform Lead conversion or update the Lead.
- Address changes on existing Contacts are written directly. The code that would create a review Task for an address change is commented out and therefore does not run.
- A `Contact_Me__c`-based monthly-donor update is also commented out and does not run.

## Source

- Trigger: [`LeadToContact.trigger`](../force-app/main/default/triggers/LeadToContact.trigger)
- Mapping and related-record logic: [`UTIL_SL_Contacts.cls`](../force-app/main/default/classes/UTIL_SL_Contacts.cls)
