-- First of all we need to duplicate the original table. With the porpouse of have a back up.
-- In this case we create a new table with the column names as the raw_countries.

CREATE TABLE clean_countries LIKE raw_countries;

-- In this query we are paisting all the data from the raw_countries table, into the new one.

INSERT INTO clean_countries
SELECT * FROM raw_countries;

-- AS we can see, there are a lot of special caracters, so we need to clean this.
-- First advice: work with a preview, it's higly recommend because you aren't modifying the table and you can see the results if you will do.
-- We are working with the TRIM() fuction that is used to remove extra spaces or other caracters.
-- Also we are working with the REGEXP_REPLACE() fuction that is used to search text and replace with something else.
-- Preview
--  										   |----> WARNING: Be carful in this step, yo dont need to delete the letters and also the spaces that are in the midle of the words. You need to agregate a space in this specific part.			
SELECT country_name AS raw, -- 				   |	
	TRIM(REGEXP_REPLACE(country_name, '[^A-Za-z ]', '')), -- What it's '[^A-Za-z ]' means? The simbol (^) means NOT, That means replace averything insted ins this range (A-Za-z ) also in lower and in uppercase and the space blancks in the middle of words.  
    TRIM(REGEXP_REPLACE(country_name, ' +', ' ')) -- What it's '( +)' means? So the function replaces any group of extra spaces with a single space, and then TRIM cleans spaces at the beginning and end.	 
FROM clean_countries;																																															 

SELECT country_name AS raw,
	TRIM(REGEXP_REPLACE(REGEXP_REPLACE(country_name,'[^A-Za-z ]',''),' +',' ')) -- Also we can join this two parts in one.
FROM clean_countries;

SET SQL_SAFE_UPDATES = 0; -- For do updates, we need to get off the safe updates. 

-- In this update block, we update all the columns.
-- Update process.

UPDATE clean_countries
SET country_name = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(country_name, '[^A-Za-z ]', ''), ' +', ' ')),
	country_code_2 = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(country_code_2, '[^A-Za-z ]', ''), ' +', ' ')),
	country_code_3 = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(country_code_3, '[^A-Za-z ]', ''), ' +', ' ')),
	region = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(region, '[^A-Za-z ]', ''), ' +', ' ')),
    sub_region = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(sub_region, '[^A-Za-z ]', ''), ' +', ' ')),
    intermediate_region = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(intermediate_region, '[^A-Za-z ]', ''), ' +', ' ')),
    MyUnknownColumn = TRIM(REGEXP_REPLACE(REGEXP_REPLACE(MyUnknownColumn, '[^A-Za-z ]', ''), ' +', ' '));
    
SELECT *
FROM clean_countries;

 -- After this we need to countinue in the standiraze process. We are putting an upper case in every firts letter.
 -- We will working with the UPPER() and LOWER() function, the UPPER() take the letter and makes an upper, and the lower makes the letter an lower.
 -- The CONCAT() function, concat the letters and makes a word.
 -- Preview.
 
SELECT country_name,
	CONCAT(
			UPPER(LEFT(country_name, 1)), -- In this case we are taking the first letter and we make it in a uppercase letter.
            LOWER(SUBSTRING(country_name, 2)) -- After this we use the SUBSTRING() function that's take all the next letters after uppercase and made in lower.
		  ) -- The CONCAT() function concat this two instructions and made one word.
FROM clean_countries;

-- Update process.

UPDATE countries_x
SET
country_code_3 = CONCAT(
			
            UPPER(LEFT(country_code_3,1)),
            LOWER(SUBSTRING(country_code_3,2))
            
            ),
intermediate_region = 	CONCAT(
			
            UPPER(LEFT(intermediate_region,1)),
            LOWER(SUBSTRING(intermediate_region,2))
            
            );

UPDATE clean_countries
SET 
	country_name = 
		CONCAT(
			UPPER(LEFT(country_name, 1)), 
            LOWER(SUBSTRING(country_name, 2)) 
		  ),
	country_code_2 = 
		CONCAT(
			UPPER(LEFT(country_code_2, 1)), 
            LOWER(SUBSTRING(country_code_2, 2)) 
		  ),
	country_code_3 = 
		CONCAT(
			UPPER(LEFT(country_code_3, 1)), 
            LOWER(SUBSTRING(country_code_3, 2)) 
		  ),
	region = 
		CONCAT(
			UPPER(LEFT(region, 1)), 
            LOWER(SUBSTRING(region, 2)) 
		  ),
	sub_region = 
		CONCAT(
			UPPER(LEFT(sub_region, 1)), 
            LOWER(SUBSTRING(sub_region, 2)) 
		  ),
	intermediate_region = 
		CONCAT(
			UPPER(LEFT(intermediate_region, 1)), 
            LOWER(SUBSTRING(intermediate_region, 2)) 
		  ),
	MyUnknownColumn = 
		CONCAT(
			UPPER(LEFT(MyUnknownColumn, 1)), 
            LOWER(SUBSTRING(MyUnknownColumn, 2)) 
		  );
          
-- We are close to the final! One of the last steps is put an capital letter after any space. That's means after one word the other will have a capital letter. Example: Costa rica / Costa Rica. 
-- In this case we need to give a proper case to the words, but MySQL doesn't offer this function, so we  are going to build our PROPER_CASE() function :)


DELIMITER // -- DELIMITER is like (;) sing.
CREATE FUNCTION PROPER_CASE(str TEXT) -- We define the function that accepts one argument str (type text).
RETURNS TEXT DETERMINISTIC -- The function always returns a TEXT string, and for the same input it will always produce the same output.
BEGIN -- Start
  DECLARE i INT DEFAULT 1; -- Loop index (which word we’re on), starting at 1.
  DECLARE words INT DEFAULT 0; -- Will hold the total number of words to process.
  DECLARE word TEXT; -- Temporary variable to store the current word.
  DECLARE result TEXT DEFAULT ''; -- Accumulator string we build the final output into.

  SET words = 1 + LENGTH(str) - LENGTH(REPLACE(str,' ','')); -- It calculates the number of words by taking the string length, subtracting the length without spaces (number of spaces), then adding 1 / "New York": 8 - 7 = 1 space + 1 space 2 words.

  WHILE i <= words DO -- Start a loop: keep going while the index i is less than or equal to the total word count.
    SET word = SUBSTRING_INDEX(SUBSTRING_INDEX(str,' ',i),' ',-1); -- First of all, splits the string by spaces and returns everything up to the i-th (the word in position number i in the sentence) space. After this From that substring, it takes everything after the last space.
    IF word != '' THEN -- Skip over empty values (from double spaces, leading/trailing spaces).
      SET result = CONCAT_WS(' ', result,
        CONCAT(UPPER(LEFT(word,1)), LOWER(SUBSTRING(word,2))) -- Appends the formatted word to the growing result string, inserting a space between words automatically.
      );
    END IF;
    SET i = i + 1;
  END WHILE;

  RETURN TRIM(result);
END //
DELIMITER ;

-- Preview 
 SELECT PROPER_CASE(country_name)
FROM clean_countries;   

-- Update process.

UPDATE clean_countries
SET country_name = PROPER_CASE(country_name),
	country_code_2 = PROPER_CASE(country_code_2),
	country_code_3 = PROPER_CASE(country_code_3),
	region = PROPER_CASE(region),	
	sub_region = PROPER_CASE(sub_region),
	intermediate_region = PROPER_CASE(intermediate_region),
	MyUnknownColumn = PROPER_CASE(MyUnknownColumn);  
    
-- Last but not least we need to remove the duplicates.
-- As we can se, we don't have an ID column, so we need to create something similar.
-- Preview.

SELECT *,
ROW_NUMBER() OVER(PARTITION BY country_name, country_code_2, country_code_3, region, sub_region, intermediate_region) AS row_num -- Basicly we are creating a row with counts how many times is repeat.
FROM clean_countries;

WITH cte AS
(
SELECT *,
ROW_NUMBER() OVER(PARTITION BY country_name, country_code_2, country_code_3, region, sub_region, intermediate_region) AS row_num -- We can't delete in a cte.
FROM clean_countries
)
SELECT *
FROM cte
WHERE row_num > 1;

-- So we need to do another table 

CREATE TABLE `clean_countries2` ( -- First we need to modify the name, in this case I put an extra caracther.
  `country_name` text,
  `country_code_2` text,
  `country_code_3` text,
  `region` text,
  `sub_region` text,
  `intermediate_region` text,
  `MyUnknownColumn` text,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM clean_countries2; 

-- Perfect! So rigth now we can insert the data-

INSERT INTO clean_countries2
SELECT *,
ROW_NUMBER() OVER(PARTITION BY country_name, country_code_2, country_code_3, region, sub_region, intermediate_region, MyUnknownColumn) AS row_num 
FROM clean_countries;

-- And the now, we are going to delete de duplicates.

DELETE 
FROM clean_countries2
WHERE row_num > 1;  -- Does it, so we dont want this row_num column

ALTER TABLE clean_countries2
DROP COLUMN row_num; -- That was beautiful.

SELECT *
FROM clean_countries2; 

-- That was everything laddys and gentelmens, I hope this will be helpful, have a nice day :)











