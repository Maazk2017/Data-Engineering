ALTER TABLE FRUIT_OPTIONS
ADD COLUMN SEARCH_ON VARCHAR(25);

UPDATE FRUIT_OPTIONS SET 
SEARCH_ON = FRUIT_NAME;

SELECT * FROM FRUIT_OPTIONS;

update smoothies.public.fruit_options
set search_on = 'Strawberry'
where fruit_name = 'Strawberries';


