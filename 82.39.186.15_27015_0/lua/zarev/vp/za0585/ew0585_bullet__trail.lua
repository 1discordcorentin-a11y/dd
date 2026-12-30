-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__trail.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r13 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r7
			if r12 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = (r8 + r5)
			r5 = r2
			if r13 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r5 = 0
			end
			K[24] = r5
			if r9 then
				r8 = rsq(r10)
				r11 = r8
			end
			r8 = r11
			if r12 then
				r11 = (r5 * D[8][1])
				K[15] = r11
			else
				K[15] = 0
			end
			if r12 then
				r11 = (r5 * D[9][1])
				K[30] = r11
			else
				K[30] = 0
			end
			if r13 then
				r11 = (r6 * D[8][2])
				r10 = r11
			else
				r10 = 0
			end
			K[16] = r10
			if r13 then
				r10 = (r6 * D[9][2])
				r11 = r10
			else
				r11 = 0
			end
			K[12] = r11
			if r12 then
				r12 = (r5 * D[10][1])
				K[24] = r12
			end
			if r13 then
				r12 = (r6 * D[10][2])
				r2 = r12
			end
			K[22] = r2
			if (not r13) then
				K[22] = 0
			end
			if (not r13) then
				K[12] = 0
			end
			if (not r13) then
				K[16] = 0
			end
			if (not r9) then
				r8 = 0
			end
			K[21] = r8
			if r9 then
				r13 = (r8 * D[8][3])
				K[20] = r13
			else
				K[20] = 0
			end
			if r9 then
				r13 = (r8 * D[9][3])
				K[7] = r13
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r8 * D[10][3])
				K[21] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r13 = A.ScaleAttr[3]
			r2 = A.ScaleAttr[4]
			r12 = (r4 + r9)
			r6 = (r9 + r8)
			r5 = (r4 + r8)
			r11 = fma(r12, 0.5, (-0.5))
			r12 = fma(r6, 0.5, (-0.5))
			r6 = fma(r5, 0.5, (-0.5))
			r5 = (r4 * 2.0)
			r10 = floor(r5)
			r5 = (r8 * 2.0)
			r14 = floor(r5)
			r5 = (r3 + (-0.15000000596046448))
			r15 = (r9 * 2.0)
			r16 = (r10 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r15)
			r15 = fma(r5, (-0.39999985694885254), 0.88999998569488525)
			r18 = fma(r5, 0.44927978515625, 1.0476800203323364)
			r19 = fma(r5, (-0.39999985694885254), 0.88999998569488525)
			r5 = (r10 > 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r6 * 0)
			r6 = (r14 < 0.0)
			r20 = (r6 and 1.0 or 0.0)
			r6 = (r14 > 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r21 = (0.0 - r17)
			r17 = (r21 + r10)
			r21 = (r3 + (-0.40000000596046448))
			r10 = (r11 * 0)
			r11 = (r12 * 0)
			r12 = (0.0 - r20)
			r20 = (r12 + r14)
			r14 = (r16 < 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = fma(r6, (-0.73333339956071386), 1)
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = fma(r5, 2.0, 0)
			r5 = (r1 * (-0.029146317580716615))
			r23 = fma(r6, 0.31786678958468478, 1)
			r24 = fma(r6, (-0.73333339956071386), 1)
			r6 = fma((-0.083333354029390752), r21, 0.79000002145767212)
			r25 = (r3 >= 0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r12)
			r12 = (r25 + r16)
			r25 = (r3 >= 0.15000000596046448)
			r16 = (r25 and 1.0 or 0.0)
			r25 = fma(r10, 2.0, 0)
			r10 = fma(r11, 2.0, 0.052359879016876221)
			r11 = fma(r26, (-1), 1)
			r27 = (0.0 - r16)
			r28 = fma(r26, r27, r26)
			r27 = fma(r26, (-1), 1)
			r29 = exp2(r5)
			r5 = fma((-0.083333354029390752), r21, 0.79000002145767212)
			r30 = fma(0.41666667080587816, r21, 1.1599999666213989)
			r21 = fma(r26, (-1), 1)
			r26 = fma(r14, r28, r11)
			r14 = fma(r23, r28, r27)
			r23 = (r3 >= 0.40000000596046448)
			r27 = (r23 and 1.0 or 0.0)
			r23 = fma(r24, r28, r21)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r12 * 0)
			r12 = (r20 * 0)
			r20 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r11 = (0.0 - r27)
			r31 = fma(r16, r11, r16)
			r16 = fma(r29, (-50.000047683761295), 50.000047683761295)
			r29 = (0.0 - r3)
			r11 = fma(r27, r29, r27)
			r29 = (r17 * 0)
			r17 = fma(r18, r31, r14)
			r14 = fma(r19, r31, r23)
			r23 = fma(r30, r11, r17)
			r30 = fma(r15, r31, r26)
			r26 = A.ScaleAttr[2]
			r15 = (r25 * r21)
			r31 = fma(r6, r11, r14)
			r14 = (r21 * r20)
			r21 = fma(r5, r11, r30)
			r11 = (r10 * r12)
			r5 = (r22 * r29)
			r30 = fma(r14, (-2.0), r20)
			r20 = (r12 * r24)
			r12 = fma(r11, (-2.0), r10)
			r10 = (r29 * r28)
			r29 = fma(r5, (-2.0), r22)
			r5 = (r1 + D[2][4])
			r1 = fma(r20, (-2.0), r24)
			r20 = fma(r10, (-2.0), r28)
			r10 = fma(r15, (-2.0), r25)
			r15 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r24 = (r5 * r5)
			r22 = (r24 * 0)
			r24 = (r22 * 0.5)
			r11 = (r24 * 1)
			r24 = (r22 * 0.5)
			r14 = (r24 * 0)
			r24 = fma(r3, 0.74000000953674316, r21)
			r21 = fma(r3, 1.4099999666213989, r23)
			r23 = fma(r3, 0.74000000953674316, r31)
			r3 = (r22 * 0.5)
			r22 = (r3 * 0)
			r3 = (r4 + (-0.5))
			r4 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r17 = (r8 + (-0.5))
			r8 = (r9 + (-0.5))
			r9 = fma(r3, 0, r30)
			r3 = fma(r17, 0, r20)
			r17 = fma(r8, 6.2831854820251465, r1)
			r8 = fma(r5, r15, r22)
			r22 = fma(r5, r25, r11)
			r11 = fma(r5, r28, r14)
			r14 = fma(r10, r16, r9)
			r10 = fma(r29, r16, r3)
			r3 = fma(r12, r16, r17)
			r17 = (r7 * r24)
			r7 = (r21 * r26)
			r21 = fma(r8, r2, r4)
			r4 = fma(r22, r2, r31)
			r31 = fma(r11, r2, r6)
			r6 = (r23 * r13)
			K[25] = (r7 * D[3][3])
			K[29] = (r17 * D[3][2])
			K[23] = (r6 * D[3][4])
			r6 = (r21 * D[5][1])
			r17 = cos(r10)
			r7 = sin(r10)
			r10 = cos(r14)
			r13 = (r21 * D[6][1])
			r23 = sin(r14)
			r14 = (r21 * D[4][1])
			r21 = sin(r3)
			r2 = cos(r3)
			r3 = fma(r4, D[5][2], r6)
			r6 = fma(r4, D[6][2], r13)
			r13 = fma(r4, D[4][2], r14)
			K[26] = (r17 * r10)
			K[14] = (r17 * r23)
			r14 = (r10 * r21)
			r4 = (r23 * r2)
			r11 = (r10 * r2)
			r10 = (r23 * r21)
			K[27] = (r17 * r2)
			K[13] = (r17 * r21)
			r21 = (0.0 - r14)
			K[10] = fma(r7, r4, r21)
			r21 = (0.0 - r4)
			K[11] = fma(r7, r14, r21)
			K[28] = (0.0 - r7)
			K[8] = fma(r7, r11, r10)
			K[9] = fma(r7, r10, r11)
			r10 = fma(r31, D[6][3], r6)
			r6 = fma(r31, D[5][3], r3)
			r3 = fma(r31, D[4][3], r13)
			K[19] = (r10 + D[6][4])
			K[17] = (r6 + D[5][4])
			K[18] = (r3 + D[4][4])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[25] * r5)
			r5 = (K[29] * r8)
			r8 = (K[23] * r7)
			r7 = (r6 * K[28])
			r9 = (r6 * K[14])
			r10 = fma(r5, K[27], r7)
			r7 = (r6 * K[26])
			r11 = fma(r5, K[10], r9)
			r9 = (0.0 * r6)
			r6 = fma(K[13], r8, r10)
			r10 = fma(0.0, r5, r9)
			r9 = fma(r5, K[8], r7)
			r7 = fma(K[11], r8, r9)
			r9 = fma(0.0, r8, r10)
			r10 = fma(K[9], r8, r11)
			r11 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = (r11 * K[24])
			r8 = (r11 * K[30])
			r5 = fma(r6, K[12], r8)
			r8 = (r11 * K[15])
			r11 = fma(r6, K[22], r7)
			r7 = fma(r6, K[16], r8)
			r6 = (0.0 + r10)
			r10 = fma(r6, K[21], r11)
			r11 = fma(r6, K[7], r5)
			r5 = (r9 + 1.0)
			r9 = fma(r6, K[20], r7)
			r6 = fma(K[19], r5, r10)
			r10 = fma(K[17], r5, r11)
			r11 = fma(K[18], r5, r9)
			r9 = (r11 * W[9][1])
			r5 = (r11 * W[11][1])
			r7 = (r11 * W[10][1])
			r8 = (r11 * W[8][1])
			r11 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[8][2], r8)
			r10 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r7)
			r6 = (r10 + W[10][4])
			r10 = (r5 + W[11][4])
			r5 = (r9 + W[9][4])
			r9 = (r11 + W[8][4])
			r3 = r9
			r2 = r5
			r1 = r6
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

