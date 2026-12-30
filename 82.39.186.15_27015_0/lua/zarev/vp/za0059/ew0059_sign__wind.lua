-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_sign__wind.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = sqrt(r2)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r5)
			r11 = sqrt(r10)
			r12 = (r8 > 0.0)
			r8 = (r7 > 0.0)
			r13 = (r11 > 0.0)
			r14 = r5
			r5 = r11
			r11 = r7
			if r12 then
				r7 = rsq(r2)
				r14 = r7
			end
			r7 = mn(0.0, r6)
			r2 = r14
			if r8 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = r9
			if (not r12) then
				r2 = 0
			end
			K[17] = r2
			if (not r12) then
				r5 = 0
			end
			K[24] = r5
			if r13 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = (r7 + (-0.0))
			r7 = clamp(r5, 0.0, 1.0)
			r5 = r10
			if r12 then
				r15 = (r2 * D[8][1])
				r11 = r15
			end
			K[21] = r11
			if r12 then
				r11 = (r2 * D[9][1])
				K[24] = r11
			end
			if r8 then
				r11 = (r9 * D[8][2])
				r15 = r11
			else
				r15 = 0
			end
			K[23] = r15
			if r8 then
				r15 = (r9 * D[9][2])
				r11 = r15
			else
				r11 = 0
			end
			K[27] = r11
			if r12 then
				r11 = (r2 * D[10][1])
				K[17] = r11
			end
			r11 = (r7 + r4)
			if r8 then
				r7 = (r9 * D[10][2])
				r14 = r7
			end
			K[26] = r14
			if (not r12) then
				K[21] = 0
			end
			if (not r8) then
				K[26] = 0
			end
			if (not r8) then
				K[27] = 0
			end
			if (not r8) then
				K[23] = 0
			end
			if r13 then
				r8 = (r10 * D[8][3])
				r12 = r8
			else
				r12 = 0
			end
			K[20] = r12
			if r13 then
				r12 = (r10 * D[9][3])
				r8 = r12
			else
				r8 = 0
			end
			K[11] = r8
			if r13 then
				r8 = (r10 * D[10][3])
				r5 = r8
			end
			K[13] = r5
			if (not r13) then
				K[13] = 0
			end
			if (not r13) then
				K[11] = 0
			end
			if (not r13) then
				K[20] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r8 = (r6 * 2.0)
			r10 = floor(r8)
			r8 = (r3 + 0)
			r12 = (r6 + r13)
			r14 = (r13 + r5)
			r7 = (r6 + r5)
			r9 = fma(r12, 0.5, (-0.5))
			r12 = fma(r14, 0.5, (-0.5))
			r14 = fma(r7, 0.5, (-0.5))
			r7 = (r13 * 2.0)
			r4 = floor(r7)
			r7 = (r10 < 0.0)
			r2 = (r7 and 1.0 or 0.0)
			r7 = (r10 > 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r12 * 0)
			r12 = (r14 * 0.087266460061073303)
			r14 = (r3 >= 0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r4 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r4 > 0.0)
			r4 = (r14 and 1.0 or 0.0)
			r14 = (r5 * 2.0)
			r17 = floor(r14)
			r14 = A.ScaleAttr[3]
			r18 = (0.0 - r16)
			r16 = (r18 + r4)
			r4 = (r1 * (-0.074000599547213899))
			r18 = fma(r8, 0, 1)
			r19 = (0.0 - r2)
			r2 = (r19 + r10)
			r10 = fma(r8, 0.23000001907348633, 1)
			r19 = fma(r8, 0.23000001907348633, 1)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = exp2(r4)
			r4 = (r17 < 0.0)
			r20 = (r4 and 1.0 or 0.0)
			r4 = (r9 * 0)
			r9 = (r17 > 0.0)
			r17 = (r9 and 1.0 or 0.0)
			r9 = A.ScaleAttr[2]
			r21 = fma(r15, (-1), 1)
			r22 = fma(r15, (-1), 1)
			r23 = fma(r15, (-1), 1)
			r24 = (0.0 - r15)
			r25 = fma(r3, r24, r15)
			r24 = fma(r4, 2.0, 0)
			r4 = fma(r7, 2.0, 0)
			r7 = fma(r12, 2.0, (-0.2617993950843811))
			r12 = (0.0 - r20)
			r20 = (r12 + r17)
			r12 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r26 = fma(r10, r25, r21)
			r21 = fma(r18, r25, r22)
			r22 = fma(r19, r25, r23)
			r23 = fma(r8, (-19.999995231629555), 19.999995231629555)
			r8 = (r16 * 0)
			r16 = fma(r3, 1.2300000190734863, r26)
			r26 = fma(r3, 1, r21)
			r21 = A.ScaleAttr[4]
			r25 = fma(r3, 1.2300000190734863, r22)
			r22 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r18 = (r24 * r8)
			r10 = (r20 * 0)
			r20 = (r2 * 0)
			r2 = (r11 * r16)
			r16 = (r26 * r9)
			r9 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r1 = fma(r18, (-2.0), r24)
			r24 = (r4 * r10)
			r18 = (r25 * r14)
			r14 = (r7 * r20)
			r25 = (r8 * r12)
			r8 = (r20 * r15)
			r20 = fma(r24, (-2.0), r4)
			r24 = (r10 * r17)
			r10 = fma(r14, (-2.0), r7)
			r14 = fma(r25, (-2.0), r12)
			r12 = fma(r8, (-2.0), r15)
			r15 = (r6 + (-0.5))
			r6 = fma(r24, (-2.0), r17)
			r17 = (r5 + (-0.5))
			r5 = (r13 + (-0.5))
			r13 = ((-0.10469736757103847) * r27)
			r24 = exp2(r13)
			r13 = fma((-13.779668519565341), r24, 13.779668519565341)
			r24 = (0.0 - r13)
			r13 = (r24 + r27)
			r24 = (r13 * 14.285715745420021)
			r13 = (r24 * 0.004999999888241291)
			r24 = (r13 * 0)
			r8 = (r13 * 0)
			r25 = (r13 * 1)
			r13 = ((-0.10469736757103847) * r27)
			r27 = exp2(r13)
			r13 = fma(r27, (-14.285715745420021), 14.285715745420021)
			r27 = fma(r17, 6.2831854820251465, r12)
			r17 = fma(r5, 0, r6)
			r6 = fma(r15, 0, r14)
			K[9] = (r18 * D[3][4])
			r18 = fma(r13, r19, r25)
			K[8] = (r16 * D[3][3])
			r16 = fma(r10, r23, r27)
			r10 = fma(r20, r23, r17)
			r17 = fma(r1, r23, r6)
			r1 = fma(r13, r22, r24)
			r24 = fma(r13, r3, r8)
			K[14] = (r2 * D[3][2])
			r2 = cos(r10)
			r8 = sin(r10)
			r10 = fma(r1, r21, r9)
			r1 = cos(r16)
			r9 = sin(r16)
			r16 = fma(r24, r21, r26)
			r26 = cos(r17)
			K[7] = sin(r17)
			r17 = (r10 * D[6][1])
			r24 = (r10 * D[4][1])
			r3 = (r10 * D[5][1])
			r10 = fma(r18, r21, r11)
			r11 = fma(r16, D[6][2], r17)
			r17 = (r8 * r1)
			r18 = (r2 * r9)
			r21 = fma(r16, D[4][2], r24)
			r24 = (r2 * r1)
			K[30] = (r26 * r1)
			K[10] = (r26 * r2)
			r2 = (r9 * r8)
			r1 = (0.0 - r18)
			K[15] = fma(K[7], r17, r1)
			r1 = fma(r16, D[5][2], r3)
			r16 = fma(r10, D[6][3], r11)
			r11 = fma(r10, D[4][3], r21)
			K[12] = (r26 * r9)
			K[28] = fma(K[7], r2, r24)
			r9 = (r26 * r8)
			r8 = fma(r10, D[5][3], r1)
			K[25] = fma(K[7], r24, r2)
			r2 = (0.0 - r17)
			K[18] = fma(K[7], r18, r2)
			K[29] = (0.0 - r9)
			K[22] = (r11 + D[4][4])
			K[19] = (r8 + D[5][4])
			K[16] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[9] * r7)
			r7 = (K[8] * r5)
			r5 = (K[14] * r8)
			r8 = (K[15] * r6)
			r9 = (K[30] * r6)
			r10 = fma(K[28], r5, r8)
			r8 = (0.0 * r6)
			r11 = (K[25] * r6)
			r6 = fma(r5, K[12], r9)
			r9 = fma(r7, K[29], r10)
			r10 = fma(0.0, r5, r8)
			r8 = fma(K[18], r5, r11)
			r11 = fma(K[7], r7, r6)
			r6 = (0.0 + r9)
			r9 = (0.0 - r7)
			r5 = fma(0.0, r9, r10)
			r10 = (0.0 - r7)
			r7 = fma(K[10], r10, r8)
			r8 = (0.0 + r11)
			r11 = (r6 * K[21])
			r10 = (r6 * K[24])
			r9 = (r6 * K[17])
			r6 = (0.0 + r7)
			r7 = fma(r8, K[23], r11)
			r11 = (r5 + 1.0)
			r5 = fma(r8, K[27], r10)
			r10 = fma(r8, K[26], r9)
			r9 = fma(r6, K[20], r7)
			r7 = fma(r6, K[11], r5)
			r5 = fma(r6, K[13], r10)
			r10 = fma(K[22], r11, r9)
			r9 = fma(K[19], r11, r7)
			r7 = fma(K[16], r11, r5)
			r5 = (r10 * W[9][1])
			r11 = (r10 * W[8][1])
			r6 = (r10 * W[10][1])
			r8 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r11)
			r11 = (r10 * W[11][1])
			r10 = fma(r9, W[10][2], r6)
			r6 = fma(r7, W[9][3], r8)
			r8 = fma(r7, W[8][3], r5)
			r5 = fma(r9, W[11][2], r11)
			r9 = fma(r7, W[10][3], r10)
			r10 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r8 = fma(r7, W[11][3], r5)
			r7 = (r9 + W[10][4])
			r9 = (r8 + W[11][4])
			r4 = r6
			r2 = r10
			r1 = r7
			r3 = r9
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

