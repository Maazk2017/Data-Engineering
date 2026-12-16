SET mystery_bag = 'The bag is empty!!';

SELECT $mystery_bag;

SET var1 = 2;
SET var2 = 5;
SET var3 = 7;

SELECT $var1+$var2+$var3;

-- Functions
CREATE OR REPLACE FUNCTION 
sum_mystery_bag_vars (var1 NUMBER, var2 NUMBER, var3 NUMBER)
RETURNS NUMBER as 'SELECT var1+var2+var3';

SELECT sum_mystery_bag_vars(12, 36, 204);

SET eeny = 4;
SET meeny = 67.2;
SET miney_mo = -39;

SELECT sum_mystery_bag_vars ($eeny, $meeny, $miney_mo);


set this = -10.5;
set that = 2;
set the_other = 1000;

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
  SELECT 'DABW006' as step
 ,( select util_db.public.sum_mystery_bag_vars($this,$that,$the_other)) as actual
 , 991.5 as expected
 ,'Mystery Bag Function Output' as description
);

--
SET alternating_caps_phrase  = 'aLtErNaTiNg CaPs!';

SELECT $alternating_caps_phrase;
SELECT INITCAP($alternating_caps_phrase);

CREATE OR REPLACE FUNCTION NEUTRALIZE_WHINING(phrase TEXT)
RETURNS TEXT AS 'SELECT INITCAP(phrase)';

SELECT NEUTRALIZE_WHINING('aLtErNaTiNg CaPs!');

SELECT CURRENT_USER(), CURRENT_ACCOUNT_NAME(), CURRENT_ORGANIZATION_NAME();


USE ROLE ACCOUNTADMIN;
CREATE USER IF NOT EXISTS SMOOTHIE_APP TYPE = SERVICE;
ALTER USER SMOOTHIE_APP SET RSA_PUBLIC_KEY = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAnJkCdNalqf8l5TsrufenMLBR2SOo666fgAfvSPf26aowe6227NLEkEeTU02q59paDSO+K9Gt6dN8ABITQoEIzd/MC5oGJ4KBUILOkrqePbQYuHQ4r9P1U4lk6mQsRKUKUpMqVSpdld6UOGhoUv4KopIyr0Nx1putm3tfZ97J/AoWTyxg7YELr+bSyDECrKjmv0ttbPA/vIsV5eRX7LY35jHJarSItahZ+tWZnyVFNhFakopF2FLuRbSMoRqgv1NU67TZ8g1jZO5K9X0Aps9r0rcIscjLx5Y0jwqU/R3yjprd05aTNSiW2HK2RBj3u3KQKWQ00ds+u+qaH4YDVYphlwIDAQAB' DEFAULT_ROLE = SYSADMIN DEFAULT_WAREHOUSE = COMPUTE_WH;
GRANT ROLE SYSADMIN TO USER SMOOTHIE_APP;

USE ROLE ACCOUNTADMIN;
ALTER ACCOUNT UNSET NETWORK_POLICY;

SELECT * FROM SMOOTHIES.PUBLIC.ORDERS;