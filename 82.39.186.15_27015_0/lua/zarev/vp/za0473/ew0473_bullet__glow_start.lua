-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__glow_start.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r3 + 0)
			r9 = (r5 * 2.0)
			r10 = (r2 * 2.0)
			r11 = floor(r9)
			r9 = floor(r10)
			r10 = (r3 + (-0.10999999940395355))
			r12 = (r3 + (-0.75999999046325684))
			r13 = (r4 + r5)
			r14 = fma(0.43076928437814282, r10, 0.50999999046325684)
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma((-3.2916666252745541), r12, 0.79000002145767212)
			r17 = fma(r7, (-2.2727272850422819), 0.75999999046325684)
			r18 = (r11 > 0.0)
			r11 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, (-2.2727272850422819), 0.75999999046325684)
			r7 = (r4 + r2)
			r19 = (0.0 - r16)
			r16 = (r19 + r11)
			r19 = (r2 + r5)
			r11 = (r8 < 0.0)
			r20 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = (r9 < 0.0)
			r21 = (r7 and 1.0 or 0.0)
			r7 = fma(0.43076928437814282, r10, 0.50999999046325684)
			r10 = (r8 > 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = fma(r19, 0.5, (-0.5))
			r19 = (r9 > 0.0)
			r9 = (r19 and 1.0 or 0.0)
			r19 = fma((-3.2916666252745541), r12, 0.79000002145767212)
			r12 = (0.0 - r20)
			r20 = (r12 + r8)
			r8 = (0.0 - r21)
			r21 = (r8 + r9)
			r8 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r13, 0.5, (-0.5))
			r13 = (r3 >= 0.10999999940395355)
			r24 = (r13 and 1.0 or 0.0)
			r13 = (r16 * 0)
			r16 = fma(r23, (-0.75999999046325684), 0.75999999046325684)
			r25 = fma(r23, (-0.75999999046325684), 0.75999999046325684)
			r26 = (0.0 - r24)
			r27 = fma(r23, r26, r23)
			r26 = (r3 >= 0.75999999046325684)
			r23 = (r26 and 1.0 or 0.0)
			r26 = (r10 * 0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = (r21 * 1)
			r21 = (r22 * 0)
			r22 = fma(r18, r27, r25)
			r18 = (0.0 - r23)
			r25 = fma(r24, r18, r24)
			r24 = fma(r17, r27, r16)
			r16 = (r20 * 1)
			r20 = (0.0 - r3)
			r17 = fma(r23, r20, r23)
			r20 = fma(r8, 2.0, 0)
			r8 = fma(r7, r25, r22)
			r22 = fma(r14, r25, r24)
			r14 = (r13 * r9)
			r25 = fma(r26, 2.0, 0)
			r26 = (r10 * r11)
			r24 = fma(r21, 2.0, 0)
			r21 = (r16 * r12)
			r7 = fma(r15, r17, r22)
			r22 = A.ScaleAttr[2]
			r15 = fma(r14, (-2.0), r9)
			r14 = (r20 * r10)
			r10 = fma(r26, (-2.0), r11)
			r26 = (r25 * r13)
			r13 = (r2 + (-0.5))
			r2 = fma(r21, (-2.0), r12)
			r21 = (r24 * r16)
			r16 = (r5 + (-0.5))
			r5 = (r4 + (-0.5))
			r4 = fma(r14, (-2.0), r20)
			r20 = fma(r26, (-2.0), r25)
			r25 = fma(r13, 0, r15)
			r15 = fma(r21, (-2.0), r24)
			r24 = fma(r16, 6.2831840515136719, r2)
			r16 = fma(r5, 0, r10)
			r10 = fma(r3, 0, r7)
			r7 = fma(r19, r17, r8)
			r17 = A.ScaleAttr[4]
			r19 = fma(r20, r1, r25)
			r20 = (r1 + D[2][4])
			r25 = fma(r15, r1, r24)
			r15 = fma(r4, r1, r16)
			r4 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r24 = (r6 * r10)
			r10 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r5 = fma(r3, 0, r7)
			r7 = (r20 * r20)
			r3 = cos(r25)
			r2 = (r5 * r22)
			r5 = sin(r25)
			r25 = sin(r19)
			r22 = (r7 * 0)
			r7 = cos(r19)
			r19 = sin(r15)
			K[15] = (r24 * D[3][2])
			r24 = cos(r15)
			K[7] = (r2 * D[3][3])
			r2 = (r22 * 0.5)
			r15 = (r2 * 0)
			r2 = (r22 * 0.5)
			r21 = (r2 * (-1))
			r2 = (r22 * 0.5)
			r22 = (r2 * 0)
			r2 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r26 = A.EmtMat0Attr[3]
			r14 = fma(r20, r4, r15)
			r4 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r12 = A.EmtMat1Attr[3]
			r11 = (r19 * r25)
			r9 = (r24 * r7)
			K[18] = (r3 * r24)
			K[19] = (r3 * r7)
			K[16] = (0.0 - r5)
			r23 = (r19 * r7)
			r7 = (r24 * r25)
			r25 = A.EmtMat2Attr[1]
			r24 = A.EmtMat2Attr[2]
			r27 = A.EmtMat2Attr[3]
			K[9] = (r3 * r19)
			K[10] = fma(r5, r9, r11)
			r9 = fma(r20, r16, r21)
			r16 = (0.0 - r7)
			K[17] = fma(r5, r23, r16)
			r16 = fma(r14, r17, r10)
			r14 = fma(r20, r1, r22)
			r22 = fma(r9, r17, r6)
			r6 = (r16 * r2)
			r2 = fma(r14, r17, r8)
			r14 = (r16 * r4)
			r4 = fma(r22, r13, r6)
			r13 = (r16 * r25)
			r16 = fma(r22, r15, r14)
			r14 = fma(r2, r26, r4)
			r4 = fma(r22, r24, r13)
			r13 = fma(r2, r12, r16)
			K[11] = (r14 + D[4][4])
			r14 = fma(r2, r27, r4)
			K[8] = (r13 + D[5][4])
			r13 = (K[11] * W[11][1])
			K[13] = (r14 + D[6][4])
			r14 = (K[11] * W[10][1])
			r2 = fma(K[8], W[11][2], r13)
			r13 = fma(K[8], W[10][2], r14)
			r14 = fma(K[13], W[11][3], r2)
			r2 = fma(K[13], W[10][3], r13)
			r13 = (r2 + W[10][4])
			r2 = (r14 + W[11][4])
			r14 = fma(0.0, r13, r2)
			r27 = (1.0 / r14)
			r14 = fma(0.0, r2, r13)
			r2 = (r14 * 0.10000000149011612)
			r13 = (0.0 - r2)
			r2 = fma(r27, r13, 0.10000000149011612)
			r13 = (0.0 - r2)
			r2 = (r14 + r13)
			r14 = (r27 * r2)
			r27 = (0.0 - W[18][2])
			r2 = fma(r14, W[18][4], r27)
			r27 = (1.0 / r2)
			r2 = (0.0 - W[18][3])
			r14 = fma(r27, r2, (-2))
			r27 = (r14 * 0.5)
			r14 = clamp(r27, 0.0, 1.0)
			K[14] = (r14 <= 0.0)
			if (not K[14]) then
			else
				K[12] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[7] * r5)
			r5 = (K[15] * r9)
			r9 = (r8 * K[16])
			r7 = (r8 * K[18])
			r6 = fma(r5, K[19], r9)
			r9 = (r8 * K[9])
			r8 = fma(r5, K[10], r7)
			r7 = (0.0 + r6)
			r6 = fma(r5, K[17], r9)
			r9 = (0.0 + r8)
			r8 = (r7 * W[12][1])
			r5 = (0.0 + r6)
			r6 = (r7 * W[13][1])
			r10 = fma(r9, W[12][2], r8)
			r8 = (r7 * W[14][1])
			r7 = fma(r9, W[13][2], r6)
			r6 = fma(r5, W[12][3], r10)
			r10 = fma(r9, W[14][2], r8)
			r8 = fma(r5, W[13][3], r7)
			r7 = (r6 + W[12][4])
			r6 = fma(r5, W[14][3], r10)
			r10 = (r8 + W[13][4])
			r8 = (K[11] + r7)
			r7 = (r6 + W[14][4])
			r6 = (K[8] + r10)
			r10 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r9 = (K[13] + r7)
			r7 = (r8 * W[2][1])
			r11 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r7)
			r7 = (r8 * W[3][1])
			r12 = fma(r9, W[0][3], r11)
			r11 = fma(r9, W[1][3], r10)
			r10 = fma(r9, W[2][3], r5)
			r5 = fma(r6, W[3][2], r7)
			r7 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r10 + W[2][4])
			r10 = fma(r9, W[3][3], r5)
			r5 = (r7 * W[7][1])
			r13 = (r7 * W[6][1])
			r7 = (r11 + 0.10000000149011612)
			r11 = (r10 + W[3][4])
			r10 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r13)
			r13 = (r8 * W[9][1])
			r12 = fma(r7, W[7][3], r10)
			r10 = fma(r7, W[6][3], r5)
			r5 = (r8 * W[8][1])
			r7 = fma(r6, W[9][2], r13)
			r13 = (r8 * W[11][1])
			r8 = fma(r11, W[7][4], r12)
			r12 = fma(r11, W[6][4], r10)
			r11 = (1.0 / r8)
			r8 = fma(r6, W[8][2], r5)
			r5 = fma(r9, W[9][3], r7)
			r7 = fma(r6, W[11][2], r13)
			r6 = fma(r9, W[8][3], r8)
			r8 = (r5 + W[9][4])
			r5 = fma(r9, W[11][3], r7)
			r7 = (r6 + W[8][4])
			r6 = (r12 * r11)
			r12 = (r5 + W[11][4])
			r5 = (r6 * r12)
			r3 = r7
			r2 = r8
			r1 = r5
			r4 = r12
			if (not K[14]) then
			else
				r1 = K[12]
				r3 = 0
				r2 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

