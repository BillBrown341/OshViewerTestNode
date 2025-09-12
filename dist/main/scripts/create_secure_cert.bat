@echo off
set local

SET "TESTCA=.\testRootCA.p12"
REM echo TESTCA = %TESTCA%
SET "TESTCACERT=.\config\trusted_certs\testRootCACert.pem"
REM echo TESTCACERT = %TESTCACERT%
SET "TESTCAALIAS=test root ca"
REM echo TESTCAALIAS = %TESTCAALIAS%
SET "TESTCADN=CN"
REM echo TESTCADN = %TESTCADN%
SET "KEYSTORE=.\config\osh-keystore.p12"
REM echo KEYSTORE = %KEYSTORE%
SET "KEY_ALIAS=jetty"
REM echo KEY_ALIAS = %KEY_ALIAS%
SET "KEYSTORE_PASS=atakatak"
REM echo KEYSTORE_PASS = %KEYSTORE_PASS%
REM SET "KSPASS_PARAM1=-storepass:env"
REM SET "KSPASS_PARAM2=KEYSTORE_PASS"
SET "HOSTNAME=ogc-demo"
REM echo HOSTNAME = %HOSTNAME%
REM Uncomment IP when address is known.
REM SET IP="34.67.197.57"
REM SET SAN="DNS:%HOSTNAME%,IP:%IP%"
SET SAN="SAN=DNS:%HOSTNAME%"
REM echo SAN = %SAN%


IF EXIST "%TESTCA%" ( echo testRootCA.p12 found ...) ELSE (
  echo "Generating testing CA at %TESTCA%"
  keytool "-genkeypair" "-v" "-keyalg" "RSA" "-keysize" "4096" "-dname" "CN=%HOSTNAME%" "-alias" "%TESTCAALIAS%" "-validity" "3650" "-keystore" "%TESTCA%" "-storetype" "PKCS12" "-storepass" "%KEYSTORE_PASS%" "-ext" "BC:critical=ca:true" "-ext" "KU:critical=digitalSignature,keyCertSign,cRLSign"
  echo "Exporting testing CA certificate to %TESTCACERT%"
  keytool "-exportcert" "-rfc" "-alias" "%TESTCAALIAS%" "-file" "%TESTCACERT%" "-keystore" "%TESTCA%" "-storepass" "%KEYSTORE_PASS%"
)

echo "Deleting previous cert in osh-keystore"
keytool "-delete" "-alias" "%KEY_ALIAS%" "-keystore" "%KEYSTORE%" "-storetype" "PKCS12" "-storepass" "%KEYSTORE_PASS%"
echo "Deleted Key Alias"
keytool "-delete" "-alias" "%TESTCAALIAS%" "-keystore" "%KEYSTORE%" "-storetype" "PKCS12" "-storepass" "%KEYSTORE_PASS%"
echo "Deleated TESTCAALIAS"
echo "Generating initial self-signed certificate in osh-keystore"
keytool "-genkeypair" "-v" "-keyalg" "RSA" "-keysize" "4096" "-validity" "1825" "-alias" "%KEY_ALIAS%" "-dname" "CN=%HOSTNAME%" "-keystore" "%KEYSTORE%" "-storetype" "PKCS12" "-storepass" "%KEYSTORE_PASS%"
echo "Importing CA cert to keystore"
keytool "-importcert" "-keystore" "%KEYSTORE%" "-alias" "%TESTCAALIAS%" "-file" "%TESTCACERT%" "-noprompt" "-storepass" "%KEYSTORE_PASS%"

echo "Signing with test CA"
REM IF %IP%="" (SAN=DNS:%HOSTNAME%) ELSE (SAN=DNS:%HOSTNAME%,IP:%IP%)
echo "Generating cert request..."
keytool -certreq -alias "%KEY_ALIAS%" -keystore "%KEYSTORE%" "-storepass" "%KEYSTORE_PASS%" > certreq.txt
echo "Generating cert from request..."
keytool -gencert -rfc -infile "certreq.txt" -outfile "tempcert" -ext "%SAN%" -alias "%TESTCAALIAS%" -validity 1825 -keystore "%TESTCA%" "-storepass" "%KEYSTORE_PASS%"
echo " Importing cert into keystore..."
keytool -importcert -file "tempcert" -alias "%KEY_ALIAS%" -keystore "%KEYSTORE%" "-storepass" "%KEYSTORE_PASS%"
echo "Certificate import completed"

