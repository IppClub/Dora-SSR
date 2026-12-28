import React, { CSSProperties } from 'react';
import clsx from 'clsx';
interface CardImageProps {
	className?: string;
	style?: CSSProperties;
	cardImageUrl: string;
	alt: string;
	title: string;
}
const CardImage: React.FC<CardImageProps> = ({
	className,
	style,
	cardImageUrl,
	alt,
	title,
}) => {
	return (
		<img
			className={clsx('card__image', className)}
			style={style}
			src={cardImageUrl} alt={alt} title={title}
		/>
	);
};
export default CardImage;