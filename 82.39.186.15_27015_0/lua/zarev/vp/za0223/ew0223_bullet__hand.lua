-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__hand.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[26] = r10
			else
				K[26] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[25] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[11] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[9] = r6
			end
			if (not r2) then
				K[25] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r6)
			r11 = (r4 + r6)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r2 * 2.0)
			r10 = floor(r11)
			r11 = (r3 + (-0.31000000238418579))
			r13 = (r6 * 2.0)
			r14 = (r12 * 0)
			r12 = floor(r13)
			r13 = (r5 * 0)
			r5 = (r9 < 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma((-1.7272734908034084), r11, 1.190000057220459)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.15999999642372131))
			r17 = fma((-1.7272734908034084), r11, 1.190000057220459)
			r18 = fma(3.0000002709302418, r11, 0.67000001668930054)
			r11 = (r7 * 0)
			r7 = fma(r16, 3.4666667991214277, 0.67000001668930054)
			r19 = fma(r16, 3.4666667991214277, 0.67000001668930054)
			r20 = fma(r16, (-3.4666667991214277), 1.190000057220459)
			r16 = (r3 + (-0.41999998688697815))
			r21 = (0.0 - r15)
			r15 = (r21 + r9)
			r9 = (r12 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = (r12 > 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = fma(r16, 0, 1)
			r22 = fma(r16, 0, 1)
			r23 = fma(r16, 0, 1)
			r16 = (r3 >= 0.15999999642372131)
			r24 = (r16 and 1.0 or 0.0)
			r16 = (r10 < 0.0)
			r25 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r21)
			r21 = (r16 + r12)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = fma(r14, 2.0, 0)
			r14 = fma(r24, (-0.67000001668930054), 0.67000001668930054)
			r12 = fma(r24, (-0.67000001668930054), 0.67000001668930054)
			r26 = fma(r13, 2.0, 0)
			r13 = (0.0 - r25)
			r25 = (r13 + r10)
			r10 = (r3 >= 0.31000000238418579)
			r13 = (r10 and 1.0 or 0.0)
			r10 = fma(r11, 2.0, 0)
			r11 = (r3 >= 0.41999998688697815)
			r27 = (r11 and 1.0 or 0.0)
			r11 = (r21 * 0)
			r21 = (r15 * 0)
			r15 = A.ScaleAttr[2]
			r28 = fma(r24, (-1.190000057220459), 1.190000057220459)
			r29 = (0.0 - r13)
			r30 = fma(r24, r29, r24)
			r24 = (r25 * 0)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r7, r30, r14)
			r14 = fma(r19, r30, r12)
			r19 = fma(r20, r30, r28)
			r20 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r12 = (0.0 - r27)
			r7 = fma(r13, r12, r13)
			r12 = (r1 + D[2][4])
			r13 = (r26 * r11)
			r29 = (r10 * r21)
			r31 = fma(r5, r7, r25)
			r5 = fma(r17, r7, r14)
			r14 = (0.0 - r3)
			r17 = fma(r27, r14, r27)
			r27 = A.ScaleAttr[3]
			r14 = fma(r18, r7, r19)
			r19 = A.ScaleAttr[4]
			r18 = (r16 * r24)
			r7 = fma(r9, r17, r31)
			r31 = fma(r22, r17, r5)
			r22 = fma(r13, (-2.0), r26)
			r13 = fma(r23, r17, r14)
			r17 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r26 = fma(r18, (-2.0), r16)
			r18 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r9 = (r24 * r20)
			r24 = (r11 * r30)
			r11 = (r21 * r28)
			r21 = fma(r29, (-2.0), r10)
			r29 = fma(r3, 1, r7)
			r7 = fma(r9, (-2.0), r20)
			r20 = fma(r24, (-2.0), r30)
			r30 = fma(r11, (-2.0), r28)
			r11 = fma(r3, 1, r31)
			r31 = fma(r3, 1, r13)
			r3 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = ((-1) * r12)
			r13 = exp2(r2)
			r2 = fma((-1.4426950199999999), r13, 1.4426950199999999)
			r13 = (0.0 - r2)
			r2 = (r13 + r12)
			r13 = (r2 * 2)
			r2 = (r13 * 0)
			r13 = (r2 * 0)
			r28 = (r2 * (-1))
			r24 = (r2 * 0)
			r2 = ((-1) * r12)
			r12 = exp2(r2)
			r2 = fma(r12, (-2), 2)
			r12 = fma(r3, 0, r7)
			r3 = fma(r4, 0.087266460061073303, r30)
			r30 = fma(r6, 0, r20)
			r6 = (r8 * r29)
			r8 = fma(r2, r17, r13)
			r13 = fma(r2, r23, r28)
			r28 = fma(r26, r1, r12)
			r12 = fma(r21, r1, r3)
			r3 = fma(r22, r1, r30)
			r30 = fma(r2, r14, r24)
			K[7] = (r6 * D[3][2])
			r6 = fma(r8, r19, r18)
			r8 = (r11 * r15)
			r11 = (r31 * r27)
			r31 = fma(r13, r19, r16)
			r13 = cos(r28)
			r16 = fma(r30, r19, r5)
			r5 = cos(r12)
			r30 = sin(r28)
			r28 = (r6 * D[6][1])
			r19 = sin(r3)
			r27 = (r6 * D[4][1])
			r15 = cos(r3)
			r3 = (r6 * D[5][1])
			r6 = sin(r12)
			K[16] = (r8 * D[3][3])
			K[17] = (r11 * D[3][4])
			r11 = fma(r31, D[6][2], r28)
			r28 = fma(r31, D[4][2], r27)
			r27 = fma(r31, D[5][2], r3)
			K[24] = (r5 * r30)
			r31 = (r30 * r19)
			r3 = (r30 * r15)
			K[19] = (r5 * r13)
			K[20] = (r5 * r19)
			r30 = (r13 * r15)
			K[30] = (r5 * r15)
			K[28] = (0.0 - r6)
			r5 = fma(r16, D[6][3], r11)
			r11 = fma(r16, D[4][3], r28)
			r28 = (r13 * r19)
			r13 = fma(r16, D[5][3], r27)
			K[10] = fma(r6, r30, r31)
			r27 = (0.0 - r28)
			K[14] = fma(r6, r3, r27)
			r27 = (0.0 - r3)
			K[12] = fma(r6, r28, r27)
			K[15] = fma(r6, r31, r30)
			K[22] = (r11 + D[4][4])
			K[21] = (r13 + D[5][4])
			K[18] = (r5 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r8)
			r8 = (K[16] * r5)
			r5 = (K[17] * r7)
			r7 = (r8 * K[28])
			r9 = (r8 * K[19])
			r10 = fma(r6, K[30], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[24])
			r8 = fma(r6, K[10], r9)
			r9 = fma(K[20], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[14], r11)
			r11 = fma(K[12], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[15], r5, r7)
			r7 = (0.0 + r11)
			r11 = (r8 * K[29])
			r5 = (r8 * K[8])
			r6 = (0.0 + r10)
			r10 = fma(r7, K[23], r11)
			r11 = (r8 * K[27])
			r8 = (r9 + 1.0)
			r9 = fma(r7, K[26], r5)
			r5 = fma(r6, K[25], r10)
			r10 = fma(r7, K[11], r11)
			r11 = fma(r6, K[13], r9)
			r9 = fma(K[22], r8, r5)
			r5 = fma(r6, K[9], r10)
			r10 = fma(K[21], r8, r11)
			r11 = (r9 * W[8][1])
			r6 = (r9 * W[11][1])
			r7 = (r9 * W[10][1])
			r12 = (r9 * W[9][1])
			r9 = fma(K[18], r8, r5)
			r5 = fma(r10, W[8][2], r11)
			r11 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[9][2], r12)
			r10 = fma(r9, W[8][3], r5)
			r5 = fma(r9, W[11][3], r11)
			r11 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r7)
			r7 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r5 = (r11 + W[10][4])
			r4 = r10
			r10 = (r6 + W[9][4])
			r2 = r7
			r3 = r10
			r1 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

