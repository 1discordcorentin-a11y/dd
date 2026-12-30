-- oink.industries
-- lua source: lua/zarev/vp/za0341/ew0341_hit__shoack_down.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = A.ScaleAttr[1]
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			K[17] = sqrt(r17)
			r15 = sqrt(r18)
			r19 = (r14 > 0.0)
			r14 = (K[17] > 0.0)
			r20 = mn(0.0, r12)
			r12 = (r20 + (-0.0))
			r20 = clamp(r12, 0.0, 1.0)
			r12 = r17
			r21 = r18
			if r19 then
				r22 = rsq(r16)
				r16 = r22
			else
				r16 = 0
			end
			r22 = r16
			if (not r19) then
				r22 = 0
			end
			r16 = r22
			if r14 then
				r23 = rsq(r17)
				r12 = r23
			end
			r23 = (r15 > 0.0)
			r15 = (r20 + r13)
			if r23 then
				r20 = rsq(r18)
				r21 = r20
			end
			if r19 then
				r20 = (r22 * r4)
				r18 = r20
			else
				r18 = 0
			end
			if r19 then
				r20 = (r22 * r6)
				r13 = r20
			else
				r13 = 0
			end
			if r19 then
				r19 = (r22 * r9)
				r16 = r19
			end
			if r14 then
				r19 = (r12 * r2)
				r22 = r19
			else
				r22 = 0
			end
			r19 = r22
			if r14 then
				r22 = (r12 * r7)
				r20 = r22
			else
				r20 = 0
			end
			if r14 then
				r22 = (r12 * r10)
				r12 = r22
			else
				r12 = 0
			end
			if (not r14) then
				r19 = 0
			end
			if r23 then
				r14 = (r21 * r5)
				r22 = r14
			else
				r22 = 0
			end
			r14 = r22
			if r23 then
				r22 = (r21 * r8)
				r17 = r22
			else
				r17 = 0
			end
			r22 = r17
			if r23 then
				r17 = (r21 * r11)
				r21 = r17
			else
				r21 = 0
			end
			if (not r23) then
				r22 = 0
			end
			if (not r23) then
				r14 = 0
			end
			r23 = (1.0 / r3)
			r3 = (r1 * r23)
			r23 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = (r1 + D[2][4])
			r26 = (r25 * (-0.029146317580716615))
			r27 = exp2(r26)
			r26 = fma((-49.498363421199251), r27, 49.498363421199251)
			r27 = (0.0 - r26)
			r26 = (r25 + r27)
			r27 = (r26 * 50.000047683761295)
			r26 = (r27 * 0.00050000002374872565)
			r27 = (r26 * 0)
			r28 = (r26 * (-1))
			r29 = (r26 * 0)
			r26 = (r28 * r20)
			r30 = (r28 * r22)
			r31 = (r28 * r13)
			r28 = fma(r27, r19, r26)
			r26 = fma(r27, r14, r30)
			r30 = fma(r27, r18, r31)
			r31 = (r25 * (-0.029146317580716615))
			r25 = exp2(r31)
			r31 = fma(r25, (-50.000047683761295), 50.000047683761295)
			r25 = (r1 * (-0.029146317580716615))
			r27 = exp2(r25)
			r25 = fma((-49.498363421199251), r27, 49.498363421199251)
			r27 = (0.0 - r25)
			r25 = (r1 + r27)
			r27 = (r25 * 50.000047683761295)
			r25 = (r27 * 0.00050000002374872565)
			r27 = (r25 * 0)
			r32 = (r25 * (-1))
			r33 = (r25 * 0)
			r25 = (r32 * r20)
			r20 = (r32 * r13)
			r13 = (r32 * r22)
			r22 = fma(r29, r12, r28)
			r28 = fma(r29, r16, r30)
			r30 = (r1 < 0.0010000000474974513)
			r32 = fma(r27, r19, r25)
			r25 = fma(r29, r21, r26)
			r26 = fma(r27, r14, r13)
			r13 = fma(r27, r18, r20)
			r18 = fma(r31, r23, r28)
			r28 = fma(r31, r17, r22)
			r22 = fma(r33, r12, r32)
			r12 = fma(r31, r24, r25)
			r31 = fma(r33, r21, r26)
			r26 = fma(r33, r16, r13)
			r16 = (r1 * (-0.029146317580716615))
			r1 = exp2(r16)
			r16 = fma(r1, (-50.000047683761295), 50.000047683761295)
			r1 = fma(r16, r17, r22)
			r22 = fma(r16, r24, r31)
			r31 = fma(r16, r23, r26)
			r16 = r31
			r31 = r1
			r1 = r22
			if r30 then
				r30 = (r23 * r23)
				r22 = fma(r17, r17, r30)
				r30 = fma(r24, r24, r22)
				r22 = rsq(r30)
				r30 = (r22 * r23)
				r23 = (r22 * r17)
				r17 = (r22 * r24)
				r24 = fma(r30, (-0.0010000000474974513), r18)
				r30 = fma(r23, (-0.0010000000474974513), r28)
				r23 = fma(r17, (-0.0010000000474974513), r12)
				r16 = r24
				r31 = r30
				r1 = r23
			end
			r23 = (0.0 - r16)
			r16 = (r18 + r23)
			r23 = (0.0 - r31)
			r31 = (r28 + r23)
			r23 = (0.0 - r1)
			r1 = (r12 + r23)
			r23 = (r16 * r4)
			r30 = (r16 * r6)
			r24 = fma(r31, r2, r23)
			r23 = (r16 * r9)
			r16 = fma(r31, r7, r30)
			r30 = fma(r1, r5, r24)
			r24 = fma(r31, r10, r23)
			r31 = fma(r1, r8, r16)
			r16 = (0.0 + r30)
			r30 = fma(r1, r11, r24)
			r1 = (0.0 + r31)
			r31 = (r16 * r16)
			r24 = (0.0 + r30)
			r30 = fma(r1, r1, r31)
			r31 = fma(r24, r24, r30)
			r30 = sqrt(r31)
			r31 = (r30 < 0.0010000000474974513)
			r30 = (r3 >= 0)
			r23 = (r30 and 1.0 or 0.0)
			r30 = r16
			r16 = r1
			r1 = r24
			if r31 then
				r31 = (r18 * r9)
				r24 = (r18 * r6)
				r17 = (r18 * r4)
				r22 = fma(r28, r10, r31)
				r31 = fma(r28, r7, r24)
				r24 = fma(r28, r2, r17)
				r17 = fma(r12, r11, r22)
				r22 = fma(r12, r8, r31)
				r31 = fma(r12, r5, r24)
				r24 = (0.0 + r17)
				r17 = (0.0 + r22)
				r22 = (0.0 + r31)
				r30 = r22
				r16 = r17
				r1 = r24
			end
			r24 = (r30 * r30)
			r17 = (r3 >= 0.2199999988079071)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r16, r16, r24)
			r24 = (r3 + (-0.2199999988079071))
			r31 = (r3 + 0)
			r26 = fma(r23, (-0.85000002384185791), 0.85000002384185791)
			r13 = fma(r23, (-0.27000001072883606), 0.27000001072883606)
			r33 = A.ScaleAttr[4]
			r21 = fma(r1, r1, r17)
			r17 = (0.0 - r22)
			r25 = fma(r23, r17, r23)
			r17 = rsq(r21)
			r21 = fma(0.48648637763942876, r24, 1)
			r23 = fma(1.2432434304601825, r24, 0.87000000476837158)
			r24 = fma(r31, 0.68181807714060261, 0.85000002384185791)
			r32 = fma(r31, 2.7272727149577176, 0.27000001072883606)
			r31 = (r3 + (-0.5899999737739563))
			r27 = (r3 >= 0.5899999737739563)
			r20 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, r25, r26)
			r24 = fma(r32, r25, r13)
			r25 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r26 = fma(0.12195138616407646, r31, 1.1799999475479126)
			r14 = (0.0 - r20)
			r29 = fma(r22, r14, r22)
			r22 = fma(0.31707313881964494, r31, 1.3300000429153442)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			K[9] = (r17 * r16)
			r16 = A.ScaleAttr[2]
			K[10] = (r17 * r1)
			K[11] = (r17 * r30)
			r17 = fma(r23, r29, r24)
			r24 = fma(r21, r29, r27)
			r29 = (0.0 - r3)
			r27 = fma(r20, r29, r20)
			r20 = (0.0 - W[16][3])
			r29 = (K[9] * r20)
			r20 = (0.0 - W[16][1])
			r21 = (K[10] * r20)
			r20 = (0.0 - W[16][2])
			r23 = (K[11] * r20)
			r20 = fma(r22, r27, r17)
			r17 = (0.0 - W[16][2])
			r22 = (0.0 - r29)
			r29 = fma(K[10], r17, r22)
			r22 = fma(r26, r27, r24)
			r24 = (0.0 - W[16][3])
			r27 = (0.0 - r21)
			r21 = fma(K[11], r24, r27)
			r27 = fma(r3, 1.4600000381469727, r20)
			r20 = (r29 * r29)
			r24 = fma(r18, r33, r25)
			r25 = A.EmtMat0Attr[4]
			r18 = (0.0 - W[16][1])
			r26 = (0.0 - r23)
			r23 = fma(K[9], r18, r26)
			r18 = fma(r3, 1.2300000190734863, r22)
			r3 = fma(r28, r33, r13)
			r28 = fma(r21, r21, r20)
			r20 = (r27 * r16)
			r27 = (r24 * r4)
			r4 = A.EmtMat1Attr[4]
			r16 = (r15 * r18)
			r15 = fma(r12, r33, r32)
			r12 = fma(r23, r23, r28)
			K[13] = (r20 * D[3][3])
			r20 = rsq(r12)
			r12 = fma(r3, r2, r27)
			r27 = A.EmtMat2Attr[4]
			r2 = (r24 * r6)
			K[18] = (r16 * D[3][2])
			r16 = (r24 * r9)
			r24 = fma(r15, r5, r12)
			r12 = fma(r3, r7, r2)
			r2 = fma(r3, r10, r16)
			K[15] = (r29 * r20)
			r29 = fma(r15, r8, r12)
			K[16] = (r24 + r25)
			K[7] = (r21 * r20)
			r21 = fma(r15, r11, r2)
			K[14] = (r23 * r20)
			K[8] = (r29 + r4)
			K[12] = (r21 + r27)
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = K[17]
			r7 = band(f2i(r5), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r5), 2)
			r5 = (r7 ~= 0)
			if r8 then
				r7 = 0.5
			else
				r7 = 0
			end
			r9 = r7
			if r5 then
				r6 = 0.5
			end
			r7 = r6
			if (not r8) then
				r9 = (-0.5)
			end
			if (not r5) then
				r7 = (-0.5)
			end
			r5 = fma(0.5, 0.20000000298023224, r7)
			r7 = fma(0.5, 0, r9)
			r9 = (K[13] * r5)
			r5 = (K[18] * r7)
			r7 = (K[11] * r9)
			r8 = (K[9] * r9)
			r6 = fma(K[15], r5, r7)
			r7 = (K[10] * r9)
			r9 = fma(K[7], r5, r8)
			r8 = (r6 + K[16])
			r6 = fma(K[14], r5, r7)
			r5 = (r9 + K[8])
			r9 = (0.0 + r8)
			r8 = (r6 + K[12])
			r6 = (0.0 + r5)
			r5 = (r9 * W[0][1])
			r7 = (r9 * W[1][1])
			r10 = (0.0 + r8)
			r8 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r7)
			r7 = fma(r6, W[2][2], r8)
			r8 = (r9 * W[3][1])
			r13 = fma(r6, W[9][2], r11)
			r11 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r5)
			r5 = fma(r10, W[2][3], r7)
			r7 = fma(r6, W[3][2], r8)
			r8 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r10, W[3][3], r7)
			r7 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r12 + 0.30000001192092896)
			r12 = (r5 + W[3][4])
			r5 = fma(r11, W[7][2], r7)
			r7 = fma(r11, W[6][2], r14)
			r11 = fma(r10, W[9][3], r13)
			r13 = fma(r8, W[7][3], r5)
			r5 = (r9 * W[8][1])
			r14 = (r9 * W[11][1])
			r9 = fma(r8, W[6][3], r7)
			r8 = (r11 + W[9][4])
			r11 = fma(r12, W[7][4], r13)
			r13 = fma(r6, W[8][2], r5)
			r5 = (1.0 / r11)
			r11 = fma(r6, W[11][2], r14)
			r6 = fma(r12, W[6][4], r9)
			r9 = fma(r10, W[8][3], r13)
			r13 = fma(r10, W[11][3], r11)
			r11 = (r6 * r5)
			r6 = (r9 + W[8][4])
			r9 = (r13 + W[11][4])
			r13 = (r11 * r9)
			r3 = r6
			r4 = r8
			r1 = r13
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

