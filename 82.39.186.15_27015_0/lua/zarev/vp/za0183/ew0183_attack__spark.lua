-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__spark.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r5 = A.RandomAttr[2]
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = (r3 >= 0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			r12 = A.EmtMat2Attr[3]
			r13 = A.EmtMat2Attr[4]
			r14 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			K[19] = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = (r5 * 2.0)
			r22 = (r4 * 2.0)
			r23 = floor(r22)
			r22 = (r9 * r2)
			r24 = (r14 * r2)
			r25 = A.RandomAttr[3]
			r26 = (r17 * r2)
			r2 = floor(r21)
			r21 = fma(r11, r7, r22)
			r22 = fma(r15, r7, r24)
			r24 = fma(r18, r7, r26)
			r7 = fma(r12, r8, r21)
			r21 = fma(K[19], r8, r22)
			r22 = (r23 < 0.0)
			r26 = (r22 and 1.0 or 0.0)
			r22 = fma(r19, r8, r24)
			r8 = (r2 < 0.0)
			r24 = (r8 and 1.0 or 0.0)
			r8 = (r2 > 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			K[7] = (r21 + r16)
			r21 = (r23 > 0.0)
			r23 = (r21 and 1.0 or 0.0)
			K[12] = (r22 + r20)
			r20 = (0.0 - r24)
			r24 = (r20 + r2)
			r2 = (r25 * 2.0)
			r20 = fma(r8, (-0.99000000022351742), 1)
			r22 = floor(r2)
			r2 = fma(r8, (-0.99000000022351742), 1)
			r8 = (r4 + r5)
			r21 = (r5 + r25)
			r16 = (0.0 - r26)
			r26 = (r16 + r23)
			r16 = (r4 + r25)
			r23 = (r1 * (-0.014499555797527194))
			K[24] = (r7 + r13)
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r21, 0.5, (-0.5))
			r21 = fma(r16, 0.5, (-0.5))
			r16 = (r22 < 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = (r7 * 0)
			r7 = (r22 > 0.0)
			r22 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r10, (-1), 1)
			r29 = fma(r10, (-1), 1)
			r30 = exp2(r23)
			r23 = (0.0 - r3)
			r31 = fma(r10, r23, r10)
			r23 = (r21 * 0)
			r21 = (0.0 - r13)
			r13 = (r21 + r22)
			r21 = (r24 * 1)
			r24 = fma(r16, 2.0, 0.087266460061073303)
			r16 = fma(r2, r31, r29)
			r29 = (0.0 - K[12])
			r2 = (r29 + W[17][1])
			r29 = fma(r7, 2.0, 0.087266460061073303)
			r7 = fma(r23, 2.0, 0.087266460061073303)
			r23 = fma(r20, r31, r28)
			r28 = fma(r30, (-100.00009536752259), 100.00009536752259)
			r30 = (r26 * 1)
			r26 = A.ScaleAttr[2]
			r20 = (0.0 - K[7])
			r31 = (r20 + W[17][2])
			r20 = (r2 * r2)
			r22 = (r24 * r21)
			r10 = (0.0 - K[24])
			r32 = (r10 + W[17][3])
			r10 = (r21 * r8)
			r21 = fma(r3, 0.0099999997764825821, r23)
			r23 = (r13 * 1)
			r13 = fma(r31, r31, r20)
			r20 = fma(r22, (-2.0), r24)
			r22 = fma(r3, 0.0099999997764825821, r16)
			r16 = fma(r10, (-2.0), r8)
			r10 = (r30 * r27)
			r8 = (r6 * r21)
			r21 = fma(r32, r32, r13)
			r13 = (r23 * r1)
			r6 = rsq(r21)
			r21 = (r7 * r30)
			r30 = fma(r10, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = (r25 + (-0.5))
			r25 = (r29 * r23)
			r23 = fma(r13, (-2.0), r1)
			r13 = (r5 + (-0.5))
			r5 = (r22 * r26)
			r22 = fma(r21, (-2.0), r7)
			r7 = fma(r27, 6.2831854820251465, r16)
			r27 = fma(r4, 6.2831854820251465, r30)
			r4 = fma(r25, (-2.0), r29)
			K[13] = (r32 * r6)
			K[27] = (r2 * r6)
			K[25] = (r31 * r6)
			r6 = fma(r13, 6.2831854820251465, r23)
			r23 = fma(r20, r28, r7)
			r20 = fma(r22, r28, r27)
			r27 = (0.0 - W[1][2])
			r22 = (K[13] * r27)
			r27 = (0.0 - W[1][3])
			r7 = (K[27] * r27)
			r27 = (0.0 - W[1][1])
			r13 = (K[25] * r27)
			r27 = fma(r4, r28, r6)
			r6 = (0.0 - W[1][3])
			r28 = (0.0 - r22)
			r22 = fma(K[25], r6, r28)
			r28 = (0.0 - W[1][1])
			r6 = (0.0 - r7)
			r7 = fma(K[13], r28, r6)
			r6 = (0.0 - W[1][2])
			r28 = (0.0 - r13)
			r13 = fma(K[27], r6, r28)
			r28 = sin(r23)
			r6 = (r22 * r22)
			r4 = cos(r23)
			r23 = sin(r20)
			K[15] = (r5 * D[3][3])
			r5 = cos(r20)
			r20 = fma(r7, r7, r6)
			r6 = sin(r27)
			K[18] = (r8 * D[3][2])
			r8 = cos(r27)
			r27 = fma(r13, r13, r20)
			r20 = rsq(r27)
			K[10] = (r5 * r4)
			K[11] = (0.0 - r23)
			r27 = (r28 * r6)
			r31 = (r4 * r8)
			K[28] = (r5 * r8)
			K[30] = fma(r23, r31, r27)
			r31 = (r4 * r6)
			r6 = (r28 * r8)
			K[8] = (r7 * r20)
			K[29] = (r5 * r28)
			K[20] = (r22 * r20)
			K[22] = (r13 * r20)
			r13 = (K[13] * K[8])
			r20 = (0.0 - r31)
			K[26] = fma(r23, r6, r20)
			r20 = (K[27] * K[22])
			r23 = (0.0 - r13)
			K[9] = fma(K[25], K[22], r23)
			r23 = (K[25] * K[20])
			r13 = (0.0 - r20)
			K[17] = fma(K[13], K[20], r13)
			r13 = (0.0 - r23)
			K[14] = fma(K[27], K[8], r13)
			r13 = A.LocalDiffAttr[1]
			r23 = A.LocalDiffAttr[2]
			r20 = A.LocalDiffAttr[3]
			r6 = (r13 * r9)
			r9 = (r13 * r14)
			r14 = (r13 * r17)
			r13 = fma(r23, r11, r6)
			r6 = fma(r23, r15, r9)
			r9 = fma(r23, r18, r14)
			r14 = fma(r20, r12, r13)
			r13 = fma(r20, K[19], r6)
			r6 = fma(r20, r19, r9)
			K[16] = (0.0 + r14)
			K[21] = (0.0 + r13)
			K[23] = (0.0 + r6)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r5 = K[12]
			r7 = K[19]
			r6 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[15] * r8)
			r8 = (K[18] * r6)
			r6 = (r9 * K[11])
			r10 = (r9 * K[10])
			r11 = fma(r8, K[28], r6)
			r6 = fma(r8, K[30], r10)
			r10 = (0.0 + r11)
			r11 = (r9 * K[29])
			r9 = (0.0 + r6)
			r6 = (K[20] * r10)
			r12 = fma(r8, K[26], r11)
			r11 = (K[8] * r10)
			r8 = (K[22] * r10)
			r10 = fma(K[9], r9, r6)
			r6 = (0.0 + r12)
			r12 = fma(K[17], r9, r11)
			r11 = fma(K[14], r9, r8)
			r9 = fma(K[27], r6, r10)
			r10 = fma(K[25], r6, r12)
			r12 = fma(K[13], r6, r11)
			r6 = (0.0 + r9)
			r9 = (0.0 + r10)
			r10 = (0.0 + r12)
			r12 = (r6 * r6)
			r11 = fma(r9, r9, r12)
			r12 = fma(r10, r10, r11)
			r11 = sqrt(r12)
			r8 = (K[7] + r9)
			r13 = (K[24] + r10)
			r14 = (K[12] + r6)
			r15 = (r11 > 0.0)
			r11 = r14
			r16 = f2i(r8)
			r17 = f2i(r13)
			if r15 then
				r15 = (K[23] * K[23])
				r18 = rsq(r12)
				r12 = (K[16] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[21], K[21], r15)
				r15 = fma(r12, r12, r20)
				r21 = (r6 * r18)
				r6 = sqrt(r15)
				r22 = (r9 * r18)
				r9 = (r10 * r18)
				r10 = r20
				if r19 then
					r10 = K[23]
				end
				r20 = r10
				if r19 then
					r5 = K[21]
				end
				r10 = r5
				if r19 then
					r7 = r12
				end
				r5 = (r6 > 0.0)
				r6 = r7
				if (not r19) then
					r19 = (K[23] * K[23])
					r7 = A.LocalVecAttr[1]
					r18 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[21], K[21], r19)
					r19 = fma(r12, r12, r24)
					r24 = rsq(r19)
					r19 = (r7 * r7)
					r7 = (K[23] * r24)
					r25 = fma(r18, r18, r19)
					r18 = (K[21] * r24)
					r19 = fma(r23, r23, r25)
					r23 = (r12 * r24)
					r24 = sqrt(r19)
					r19 = (r18 * r24)
					r18 = (r7 * r24)
					r7 = (r23 * r24)
					r20 = r18
					r6 = r7
					r10 = r19
				end
				if r5 then
					r5 = (r20 * 4.1999998092651367)
					r20 = rsq(r15)
					r15 = (K[23] * r20)
					r19 = (K[21] * r20)
					r7 = (r12 * r20)
					r12 = (r6 * 4.1999998092651367)
					r6 = (r15 * r21)
					r15 = fma(r19, r22, r6)
					r22 = fma(r7, r9, r15)
					r15 = (r10 * 4.1999998092651367)
					r10 = fma(r22, r5, r14)
					r5 = fma(r22, r15, r8)
					r15 = fma(r22, r12, r13)
					r11 = r10
					r16 = f2i(r5)
					r17 = f2i(r15)
				end
			end
			r15 = (r11 * W[0][1])
			r5 = (r11 * W[1][1])
			r10 = (r11 * W[8][1])
			r22 = fma(i2f(r16), W[0][2], r15)
			r15 = fma(i2f(r16), W[1][2], r5)
			r5 = (r11 * W[3][1])
			r12 = fma(i2f(r16), W[8][2], r10)
			r10 = (r11 * W[2][1])
			r13 = fma(i2f(r17), W[0][3], r22)
			r22 = fma(i2f(r16), W[2][2], r10)
			r10 = (r13 + W[0][4])
			r13 = fma(i2f(r17), W[2][3], r22)
			r22 = fma(i2f(r17), W[1][3], r15)
			r15 = fma(i2f(r16), W[3][2], r5)
			r5 = (r10 * W[7][1])
			r8 = (r13 + W[2][4])
			r13 = (r22 + W[1][4])
			r22 = (r10 * W[6][1])
			r10 = fma(i2f(r17), W[3][3], r15)
			r15 = (r8 + 0.10000000149011612)
			r8 = fma(r13, W[7][2], r5)
			r5 = fma(r13, W[6][2], r22)
			r13 = (r10 + W[3][4])
			r10 = fma(r15, W[7][3], r8)
			r8 = fma(r15, W[6][3], r5)
			r15 = (r11 * W[11][1])
			r5 = fma(r13, W[7][4], r10)
			r10 = fma(r13, W[6][4], r8)
			r13 = (1.0 / r5)
			r5 = (r11 * W[9][1])
			r11 = fma(i2f(r16), W[11][2], r15)
			r15 = fma(i2f(r16), W[9][2], r5)
			r5 = fma(i2f(r17), W[11][3], r11)
			r11 = (r10 * r13)
			r13 = fma(i2f(r17), W[9][3], r15)
			r15 = (r13 + W[9][4])
			r13 = fma(i2f(r17), W[8][3], r12)
			r12 = (r5 + W[11][4])
			r5 = (r13 + W[8][4])
			r13 = (r11 * r12)
			r4 = r5
			r3 = r15
			r1 = r13
			r2 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

