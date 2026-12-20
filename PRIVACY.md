# Privacy

Register-DeGoogled is a client for the Digitales Register used by schools in
South Tyrol. This page says what the app does with your data. It describes what
the code of this project does; read it together with the privacy policy of your
school and of the Digitales Register.

## What the app sends, and where

- The app connects to the Digitales Register server of your school (an address
  like `yourschool.digitalesregister.it`), with the login you enter, exactly as
  the website does. The operator of that server sees these requests.
- The app has no analytics, no crash reporting and no advertising, and it does
  not use Google Play Services or Firebase. It works on phones without Google
  Play. The maintainer of this fork runs no server and receives no data.
- Announcements and polls from the server of the upstream project
  (`api.digitalesregister.com`) are switched off in this fork. The app does not
  contact that server.
- If you open Teachino from the app, the Teachino website is shown inside the
  app. Teachino is run by its own provider.
- Links you tap (for example to this project on GitHub) open in your browser.

## What stays on your phone

- Your saved logins, settings and the register data the app keeps so it can show
  it quickly and offline.
- If you turn it on, entries the app writes into your phone's calendar.
- Notifications are created on your phone by the app itself.

## Deleting your data

- Delete the data on your phone: remove the account in the app, or clear the
  app's storage in the Android settings (Apps, Register, Storage, Clear data),
  or uninstall the app.
- The maintainer of this fork stores nothing.
- Your data in the Digitales Register itself belongs to your school and the
  operator of the register. To change or delete it, ask them. The app cannot.

## Questions

Open an issue: https://github.com/ZevroGD/Register-DeGoogled/issues
