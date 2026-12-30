-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_charge__trail_02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r4)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r5)
			r12 = D[10][3]
			r13 = r2
			if r9 then
				r14 = rsq(r4)
				r4 = r14
			else
				r4 = 0
			end
			r14 = (r6 > 0.0)
			r6 = r4
			if r10 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r9) then
				r6 = 0
			end
			K[12] = r6
			r7 = (r11 + (-0.0))
			r11 = clamp(r7, 0.0, 1.0)
			if (not r10) then
				r4 = 0
			end
			K[29] = r4
			if r14 then
				r7 = rsq(r8)
				r12 = r7
			end
			r7 = (r11 + r2)
			r11 = r12
			if r9 then
				r12 = (r6 * D[8][1])
				K[17] = r12
			else
				K[17] = 0
			end
			if r9 then
				r12 = (r6 * D[9][1])
				K[30] = r12
			else
				K[30] = 0
			end
			if r10 then
				r12 = (r4 * D[8][2])
				r2 = r12
			else
				r2 = 0
			end
			K[14] = r2
			if r10 then
				r2 = (r4 * D[9][2])
				r12 = r2
			else
				r12 = 0
			end
			K[26] = r12
			if r9 then
				r9 = (r6 * D[10][1])
				K[12] = r9
			end
			if r10 then
				r9 = (r4 * D[10][2])
				K[29] = r9
			end
			if (not r10) then
				K[26] = 0
			end
			if (not r10) then
				K[14] = 0
			end
			if (not r14) then
				r11 = 0
			end
			K[16] = r11
			if (not r14) then
				r13 = 0
			end
			K[7] = r13
			if r14 then
				r13 = (r11 * D[8][3])
				K[11] = r13
			else
				K[11] = 0
			end
			if r14 then
				r13 = (r11 * D[9][3])
				K[7] = r13
			end
			if r14 then
				r14 = (r11 * D[10][3])
				K[16] = r14
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r13 = (r5 * 2.0)
			r10 = floor(r13)
			r13 = (r14 * 2.0)
			r9 = floor(r13)
			r13 = (r3 + 0)
			r4 = (r10 > 0.0)
			r6 = (r4 and 1.0 or 0.0)
			r4 = (r10 < 0.0)
			r10 = (r4 and 1.0 or 0.0)
			r4 = fma(r13, 1.0333331015375018, 0.74000000953674316)
			r12 = fma(r13, 0, 1)
			r2 = fma(r13, 1.0333331015375018, 0.74000000953674316)
			r13 = (r3 + (-0.30000001192092896))
			r8 = (0.0 - r10)
			r10 = (r6 + r8)
			r6 = (r3 + (-0.50999999046325684))
			r8 = (r3 + (-0.79000002145767212))
			r15 = (r11 * 2.0)
			r16 = (r9 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r15)
			r15 = (r9 < 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma((-0.28571404242999643), r13, 1.0499999523162842)
			r18 = fma(0, r13, 1)
			r19 = fma((-0.28571404242999643), r13, 1.0499999523162842)
			r13 = fma((-1.4642856458620226), r6, 0.99000000953674316)
			r20 = fma(0, r6, 1)
			r21 = fma((-1.4642856458620226), r6, 0.99000000953674316)
			r6 = fma((-0.57142851060749911), r8, 0.57999998331069946)
			r22 = (0.0 - r9)
			r9 = (r17 + r22)
			r22 = (r3 >= 0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0.30000001192092896)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r16 > 0.0)
			r24 = (r22 and 1.0 or 0.0)
			r22 = fma(r17, (-0.74000000953674316), 0.74000000953674316)
			r25 = fma(r17, (-1), 1)
			r26 = fma(r17, (-0.74000000953674316), 0.74000000953674316)
			r27 = (0.0 - r23)
			r28 = fma(r17, r27, r17)
			r17 = (r16 < 0.0)
			r16 = (r17 and 1.0 or 0.0)
			r17 = fma(0, r8, 1)
			r27 = fma(r4, r28, r22)
			r4 = (r14 + r11)
			r22 = (r5 + r11)
			r29 = (0.0 - r16)
			r16 = (r24 + r29)
			r29 = (r5 + r14)
			r24 = fma((-0.57142851060749911), r8, 0.57999998331069946)
			r8 = fma(r4, 0.5, (-0.5))
			r4 = fma(r22, 0.5, (-0.5))
			r22 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = fma(r29, 0.5, (-0.5))
			r29 = (r9 * 0)
			r9 = A.ScaleAttr[2]
			r33 = (r3 >= 0.50999999046325684)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (r4 * 0)
			r4 = (r32 * 0)
			r32 = (r8 * 0)
			r8 = (r3 >= 0.79000002145767212)
			r35 = (r8 and 1.0 or 0.0)
			r8 = fma(r12, r28, r25)
			r25 = (0.0 - r34)
			r12 = fma(r23, r25, r23)
			r25 = fma(r33, 2.0, 0)
			r33 = fma(r4, 2.0, 0)
			r4 = (r10 * 0)
			r10 = fma(r2, r28, r26)
			r28 = (r16 * 0)
			r16 = (r33 * r29)
			r2 = (0.0 - r35)
			r26 = fma(r34, r2, r34)
			r2 = fma(r18, r12, r8)
			r8 = (r25 * r4)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r29 * r22)
			r29 = (r4 * r31)
			r4 = (r28 * r30)
			r34 = fma(r20, r26, r2)
			r2 = fma(r32, 2.0, 0)
			r32 = (r11 + (-0.5))
			r11 = fma(r18, (-2.0), r22)
			r22 = fma(r29, (-2.0), r31)
			r31 = (r5 + (-0.5))
			r5 = fma(r4, (-2.0), r30)
			r30 = fma(r15, r12, r27)
			r27 = fma(r19, r12, r10)
			r10 = (0.0 - r3)
			r12 = fma(r35, r10, r35)
			r35 = fma(r16, (-2.0), r33)
			r16 = fma(r8, (-2.0), r25)
			r25 = (r2 * r28)
			r28 = (r14 + (-0.5))
			r14 = fma(r31, 6.2831854820251465, r11)
			r31 = fma(r32, 6.2831854820251465, r22)
			r22 = fma(r13, r26, r30)
			r30 = fma(r21, r26, r27)
			r26 = fma(r25, (-2.0), r2)
			r25 = fma(r28, 6.2831854820251465, r5)
			r28 = fma(r35, r1, r14)
			r14 = A.ScaleAttr[3]
			r35 = fma(r16, r1, r31)
			r16 = fma(r17, r12, r34)
			r17 = fma(r6, r12, r22)
			r22 = fma(r24, r12, r30)
			r30 = fma(r26, r1, r25)
			r26 = sin(r28)
			r25 = fma(r3, 1, r16)
			r16 = cos(r28)
			r28 = fma(r3, 0.46000000834465027, r17)
			r17 = cos(r35)
			r1 = fma(r3, 0.46000000834465027, r22)
			r3 = sin(r35)
			r35 = sin(r30)
			r22 = (r25 * r9)
			r25 = cos(r30)
			r30 = (r7 * r28)
			K[19] = (r22 * D[3][3])
			r22 = (r26 * r17)
			r28 = (r3 * r16)
			r7 = (r1 * r14)
			r14 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r12 = (r17 * r16)
			K[27] = (r30 * D[3][2])
			r30 = (r26 * r3)
			r24 = (0.0 - r28)
			K[13] = fma(r35, r22, r24)
			K[25] = (r7 * D[3][4])
			K[9] = (r25 * r17)
			K[8] = (r25 * r3)
			K[10] = fma(r35, r30, r12)
			K[18] = fma(r35, r12, r30)
			r12 = (0.0 - r22)
			K[15] = fma(r35, r28, r12)
			K[28] = (r25 * r16)
			K[23] = (r25 * r26)
			K[20] = (0.0 - r35)
			r35 = (r14 * D[4][1])
			r25 = (r14 * D[6][1])
			r26 = (r14 * D[5][1])
			r14 = fma(r1, D[4][2], r35)
			r35 = fma(r1, D[6][2], r25)
			r25 = fma(r1, D[5][2], r26)
			r26 = fma(r9, D[4][3], r14)
			r14 = fma(r9, D[5][3], r25)
			K[21] = (r26 + D[4][4])
			r26 = fma(r9, D[6][3], r35)
			K[22] = (r14 + D[5][4])
			K[24] = (r26 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r8)
			r8 = (K[27] * r6)
			r6 = (r5 * K[13])
			r9 = (K[25] * r7)
			r7 = (r5 * K[10])
			r10 = fma(r8, K[9], r6)
			r6 = fma(r8, K[8], r7)
			r7 = fma(K[18], r9, r10)
			r10 = (r5 * K[23])
			r11 = (0.0 * r5)
			r5 = fma(K[15], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(r8, K[20], r10)
			r10 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r6 * K[17])
			r11 = fma(K[28], r9, r7)
			r7 = (r6 * K[30])
			r12 = fma(r8, K[14], r5)
			r5 = (0.0 + r11)
			r11 = fma(0.0, r9, r10)
			r10 = (r6 * K[12])
			r6 = fma(r8, K[26], r7)
			r7 = fma(r5, K[11], r12)
			r12 = (r11 + 1.0)
			r11 = fma(r8, K[29], r10)
			r10 = fma(r5, K[7], r6)
			r6 = fma(K[21], r12, r7)
			r7 = fma(r5, K[16], r11)
			r11 = fma(K[22], r12, r10)
			r10 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r8 = fma(K[24], r12, r7)
			r12 = (r6 * W[2][1])
			r7 = (r6 * W[11][1])
			r9 = (r6 * W[9][1])
			r13 = fma(r11, W[0][2], r10)
			r10 = fma(r11, W[1][2], r5)
			r5 = (r6 * W[3][1])
			r14 = fma(r11, W[2][2], r12)
			r12 = (r6 * W[8][1])
			r6 = fma(r11, W[11][2], r7)
			r7 = fma(r8, W[0][3], r13)
			r13 = fma(r8, W[1][3], r10)
			r10 = fma(r11, W[3][2], r5)
			r5 = fma(r8, W[2][3], r14)
			r14 = fma(r11, W[9][2], r9)
			r9 = fma(r11, W[8][2], r12)
			r11 = (r7 + W[0][4])
			r7 = (r13 + W[1][4])
			r13 = fma(r8, W[3][3], r10)
			r10 = (r5 + W[2][4])
			r5 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[9][3], r14)
			r14 = (r11 * W[7][1])
			r12 = (r11 * W[6][1])
			r11 = (r13 + W[3][4])
			r13 = (r10 + 0.10000000149011612)
			r10 = fma(r8, W[8][3], r9)
			r8 = (r5 + W[11][4])
			r5 = fma(r7, W[7][2], r14)
			r14 = fma(r7, W[6][2], r12)
			r12 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r10 = fma(r13, W[7][3], r5)
			r5 = fma(r13, W[6][3], r14)
			r14 = fma(r11, W[7][4], r10)
			r10 = fma(r11, W[6][4], r5)
			r5 = (1.0 / r14)
			r14 = (r10 * r5)
			r5 = (r14 * r8)
			r4 = r6
			r3 = r12
			r1 = r5
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

