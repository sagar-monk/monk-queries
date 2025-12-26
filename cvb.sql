-- see if column cvb_offer_header_mobile_font_size exists in any of the 3 theme tables
SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM
    INFORMATION_SCHEMA.COLUMNS
WHERE
    TABLE_SCHEMA = 'monk'
    AND COLUMN_NAME = 'cvb_offer_header_mobile_font_size'
    AND TABLE_NAME IN ('mr_funnel_theme', 'mr_funnel_theme_ext', 'mr_funnel_theme_ext2');

-- Add new cvb fields with their default values
ALTER TABLE `mr_funnel_theme_ext2`
ADD COLUMN `cvb_widget_mobile_margin` VARCHAR(128) DEFAULT '0px 0px 0px 0px',
ADD COLUMN `cvb_widget_margin` VARCHAR(128) DEFAULT '0px 0px 0px 0px',
ADD COLUMN `cvb_offer_border_width` VARCHAR(128) DEFAULT '0',
ADD COLUMN `cvb_offer_border_color` VARCHAR(128) DEFAULT 'transparent',
ADD COLUMN `cvb_offer_header_font_family` VARCHAR(128) DEFAULT 'inherit';

-- Debug see if source and target columns are accurate
SELECT
    -- IDs for verification
    target.id,

    -- Data from Main Theme Table
    main.offer_border_width AS source_border_width,
    target.cvb_offer_border_width AS target_border_width,

    -- Data from Extension 1 Table
    ext1.widget_mobile_margin AS source_mobile_margin,
    target.cvb_widget_mobile_margin AS target_mobile_margin

FROM mr_funnel_theme_ext2 AS target
INNER JOIN mr_funnel_theme AS main
    ON target.id = main.id
INNER JOIN mr_funnel_theme_ext AS ext1
    ON target.id = ext1.id
INNER JOIN mr_shop_funnel AS funnel
    ON main.funnel_id = funnel.id
WHERE
    funnel.funnel_type = 'cvb'
    AND funnel.is_delete = 0
    AND funnel.is_enable = 1;


-- copy the fields from source to target columns
UPDATE mr_funnel_theme_ext2 AS target
-- Join Main Theme Table
INNER JOIN mr_funnel_theme AS main
    ON target.id = main.id
-- Join Extension 1 Table
INNER JOIN mr_funnel_theme_ext AS ext1
    ON target.id = ext1.id
-- Join Funnel Table (For Filtering)
INNER JOIN mr_shop_funnel AS funnel
    ON main.funnel_id = funnel.id
SET
    -- 1. Copy from Main Table
    target.cvb_offer_border_width       = main.offer_border_width,
    target.cvb_offer_border_color       = main.offer_border_color,

    -- 2. Copy from Extension 1
    target.cvb_widget_mobile_margin     = ext1.widget_mobile_margin,
    target.cvb_widget_margin            = ext1.widget_margin,
    target.cvb_offer_header_font_family = ext1.offer_header_font_family
WHERE
    funnel.funnel_type = 'cvb'
    AND funnel.is_delete = 0
    AND funnel.is_enable = 1;