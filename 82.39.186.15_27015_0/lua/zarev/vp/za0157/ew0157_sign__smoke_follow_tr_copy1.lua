-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__smoke_follow_tr_copy1.lua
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
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r2 = A.RandomAttr[3]
			r7 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[4]
			r12 = (r4 * 2.0)
			r13 = floor(r12)
			r12 = (r2 * 2.0)
			r14 = floor(r12)
			r12 = (r5 * 2.0)
			r15 = floor(r12)
			r12 = (r3 + (-0.0099999997764825821))
			r16 = (r3 + (-0.54000002145767212))
			r17 = (r13 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r14 > 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = fma(1.4528300370285054, r12, 0.28999999165534973)
			r20 = (r13 < 0.0)
			r13 = (r20 and 1.0 or 0.0)
			r20 = (r14 < 0.0)
			r14 = (r20 and 1.0 or 0.0)
			r20 = fma(1.4528300370285054, r12, 0.28999999165534973)
			r12 = (r3 >= 0.0099999997764825821)
			r21 = (r12 and 1.0 or 0.0)
			r12 = fma(0.65217409895589495, r16, 1.059999942779541)
			r22 = fma(0.65217409895589495, r16, 1.059999942779541)
			r16 = (r4 + r5)
			r23 = (r5 + r2)
			r24 = (r4 + r2)
			r25 = (0.0 - r13)
			r13 = (r18 + r25)
			r25 = (r3 >= 0.54000002145767212)
			r18 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r14)
			r14 = (r19 + r25)
			r19 = (r15 > 0.0)
			r25 = (r19 and 1.0 or 0.0)
			r19 = fma(r21, (-0.28999999165534973), 0.28999999165534973)
			r26 = fma(r16, 0.5, (-0.5))
			r16 = fma(r21, (-0.28999999165534973), 0.28999999165534973)
			r27 = fma(r23, 0.5, (-0.5))
			r23 = (r1 * (-0.029146317580716615))
			r28 = (r15 < 0.0)
			r15 = (r28 and 1.0 or 0.0)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r24, 0.5, (-0.5))
			r24 = (0.0 - r18)
			r29 = fma(r21, r24, r21)
			r21 = exp2(r23)
			r23 = (r26 * 0)
			r26 = (r27 * 0)
			r27 = (0.0 - r15)
			r15 = (r25 + r27)
			r25 = (r28 * 0.01745329238474369)
			r28 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r30 = fma(r17, r29, r19)
			r17 = (0.0 - r3)
			r19 = fma(r18, r17, r18)
			r18 = fma(r23, 2.0, 0)
			r23 = fma(r26, 2.0, 0)
			r26 = fma(r25, 2.0, (-0.01745329238474369))
			r25 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = fma(r20, r29, r16)
			r20 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r29 = A.EmtMat1Attr[3]
			r33 = A.EmtMat1Attr[4]
			r34 = fma(r21, (-50.000047683761295), 50.000047683761295)
			r21 = A.EmtMat2Attr[1]
			r35 = A.EmtMat2Attr[2]
			r36 = A.EmtMat2Attr[3]
			r37 = A.EmtMat2Attr[4]
			r38 = (r15 * 0)
			r15 = (r14 * 0)
			r14 = (r13 * 1)
			r13 = fma(r12, r19, r30)
			r12 = A.EmtMat0Attr[1]
			r30 = A.EmtMat0Attr[2]
			r39 = A.EmtMat0Attr[3]
			r40 = A.EmtMat0Attr[4]
			r41 = (r1 + D[2][4])
			r1 = fma(r22, r19, r32)
			r22 = (r18 * r38)
			r32 = (r38 * r7)
			r38 = (r23 * r15)
			r19 = (r26 * r14)
			r42 = fma(r3, 1.3600000143051147, r13)
			r13 = fma(r3, 1.3600000143051147, r1)
			r3 = fma(r22, (-2.0), r18)
			r18 = fma(r32, (-2.0), r7)
			r7 = fma(r38, (-2.0), r23)
			r38 = fma(r19, (-2.0), r26)
			r19 = (r15 * r8)
			r15 = (r14 * r9)
			r14 = (r41 * (-0.23446521317051744))
			r26 = exp2(r14)
			r14 = fma((-6.1531303535027346), r26, 6.1531303535027346)
			r26 = (0.0 - r14)
			r14 = (r41 + r26)
			r26 = (r14 * 6.6666677263049641)
			r14 = (r26 * 0.0030000000260770321)
			r26 = (r14 * 0)
			r23 = (r14 * (-1))
			r32 = (r14 * 0)
			r14 = (r41 * (-0.23446521317051744))
			r41 = exp2(r14)
			r14 = fma(r41, (-6.6666677263049641), 6.6666677263049641)
			r41 = fma(r14, r28, r26)
			r28 = fma(r14, r27, r23)
			r27 = fma(r19, (-2.0), r8)
			r8 = fma(r15, (-2.0), r9)
			r9 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = fma(r41, r11, r25)
			r25 = (r4 + (-0.5))
			r4 = fma(r14, r24, r32)
			r14 = fma(r28, r11, r17)
			r17 = fma(r9, 6.2831840515136719, r8)
			r9 = fma(r2, 0, r27)
			r2 = (r5 * r12)
			r12 = fma(r25, 0, r18)
			r25 = (r6 * r42)
			r42 = fma(r4, r11, r31)
			r4 = fma(r38, r34, r17)
			r17 = fma(r7, r34, r9)
			r9 = (r5 * r20)
			r20 = fma(r3, r34, r12)
			r34 = fma(r14, r30, r2)
			r30 = (r5 * r21)
			K[7] = (r25 * D[3][2])
			r25 = (r13 * r10)
			r10 = fma(r14, r16, r9)
			r16 = cos(r4)
			r9 = fma(r42, r39, r34)
			r39 = sin(r20)
			r34 = cos(r20)
			r20 = fma(r14, r35, r30)
			r14 = cos(r17)
			r35 = sin(r17)
			r17 = sin(r4)
			K[13] = (r25 * D[3][3])
			r25 = fma(r42, r29, r10)
			K[8] = (r9 + r40)
			r40 = fma(r42, r36, r20)
			K[16] = (r25 + r33)
			r33 = (0.0 - W[17][1])
			r25 = (K[8] + r33)
			K[15] = (r16 * r39)
			r33 = (r39 * r14)
			r20 = (r39 * r35)
			r39 = (r34 * r14)
			K[17] = (r16 * r14)
			K[9] = (r16 * r34)
			K[10] = (0.0 - r17)
			r16 = (0.0 - W[17][2])
			r14 = (K[16] + r16)
			r16 = (r25 * r25)
			K[12] = (r40 + r37)
			r37 = (r34 * r35)
			K[14] = fma(r17, r39, r20)
			r20 = fma(r14, r14, r16)
			r16 = (0.0 - W[17][3])
			r14 = (K[12] + r16)
			r16 = (0.0 - r37)
			K[11] = fma(r17, r33, r16)
			r16 = fma(r14, r14, r20)
			r20 = sqrt(r16)
			r16 = mn(r20, 3.5)
			K[18] = (r16 * 0.2857142857142857)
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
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
			r5 = fma(0.5, 0, r8)
			r8 = (K[7] * r5)
			r5 = fma(0.5, 0, r9)
			r9 = (K[13] * r5)
			r5 = (r9 * K[10])
			r7 = (r9 * K[9])
			r6 = fma(r8, K[17], r5)
			r5 = (r9 * K[15])
			r9 = fma(r8, K[14], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[11], r5)
			r8 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r5 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = (0.0 + r6)
			r6 = fma(r8, W[12][2], r9)
			r9 = fma(r8, W[13][2], r5)
			r5 = fma(r8, W[14][2], r10)
			r8 = fma(r7, W[12][3], r6)
			r6 = fma(r7, W[13][3], r9)
			r9 = fma(r7, W[14][3], r5)
			r7 = (r8 + W[12][4])
			r8 = (r6 + W[13][4])
			r6 = (r9 + W[14][4])
			r9 = fma(r7, K[18], K[8])
			r7 = fma(r8, K[18], K[16])
			r8 = fma(r6, K[18], K[12])
			r6 = (r9 * W[0][1])
			r5 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = fma(r7, W[0][2], r6)
			r6 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r13 = fma(r7, W[9][2], r11)
			r11 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r6)
			r6 = fma(r8, W[2][3], r5)
			r5 = fma(r7, W[3][2], r10)
			r10 = fma(r8, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r6 + W[2][4])
			r6 = fma(r8, W[3][3], r5)
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.30000001192092896)
			r12 = (r6 + W[3][4])
			r6 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r14)
			r14 = (r9 * W[8][1])
			r11 = (r9 * W[11][1])
			r9 = fma(r13, W[7][3], r6)
			r6 = fma(r13, W[6][3], r5)
			r5 = fma(r7, W[8][2], r14)
			r14 = fma(r7, W[11][2], r11)
			r11 = (r10 + W[9][4])
			r10 = fma(r12, W[7][4], r9)
			r9 = fma(r12, W[6][4], r6)
			r6 = (1.0 / r10)
			r10 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[11][3], r14)
			r14 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r5 = (r9 * r6)
			r6 = (r5 * r10)
			r2 = r14
			r4 = r11
			r1 = r6
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

