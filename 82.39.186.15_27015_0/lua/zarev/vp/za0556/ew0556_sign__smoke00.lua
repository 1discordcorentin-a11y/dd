-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__smoke00.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r2 = (r4 * 2.0)
			r7 = floor(r2)
			r2 = (r3 + (-0.54000002145767212))
			r8 = A.RandomAttr[3]
			r9 = (r5 * 2.0)
			r10 = floor(r9)
			r9 = (r7 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r7 < 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.0099999997764825821))
			r12 = fma(1.1304350530267564, r2, 1.059999942779541)
			r13 = (r10 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r8 * 2.0)
			r15 = (r10 < 0.0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = floor(r13)
			r13 = (0.0 - r7)
			r7 = (r11 + r13)
			r13 = (r3 >= 0.0099999997764825821)
			r11 = (r13 and 1.0 or 0.0)
			r13 = fma(1.4528300370285054, r9, 0.28999999165534973)
			r16 = fma(1.4528300370285054, r9, 0.28999999165534973)
			r9 = fma(1.1304350530267564, r2, 1.059999942779541)
			r2 = (0.0 - r10)
			r10 = (r14 + r2)
			r2 = (r4 + r5)
			r14 = (r4 + r8)
			r17 = (r15 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r1 + D[2][4])
			r19 = (r15 < 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = (r1 * (-0.029146317580716615))
			r1 = (r3 >= 0.54000002145767212)
			r20 = (r1 and 1.0 or 0.0)
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = (0.0 - r15)
			r15 = (r18 + r1)
			r1 = fma(r11, (-0.28999999165534973), 0.28999999165534973)
			r18 = fma(r11, (-0.28999999165534973), 0.28999999165534973)
			r21 = (0.0 - r20)
			r22 = fma(r11, r21, r11)
			r11 = (r5 + r8)
			r21 = fma(r13, r22, r1)
			r13 = exp2(r19)
			r19 = fma(r16, r22, r18)
			r16 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r1 = fma(r2, 0.5, (-0.5))
			r2 = fma(r11, 0.5, (-0.5))
			r11 = (r10 * 0)
			r10 = (0.0 - r3)
			r23 = fma(r20, r10, r20)
			r10 = (r7 * 1)
			r7 = fma(r14, 0.5, (-0.5))
			r14 = (r1 * 0)
			r1 = (r2 * 0)
			r2 = fma(r9, r23, r19)
			r9 = (r15 * 0)
			r15 = fma(r12, r23, r21)
			r12 = fma(r14, 2.0, 0)
			r14 = fma(r1, 2.0, 0)
			r1 = (r7 * 0.01745329238474369)
			r7 = (r8 + (-0.5))
			r8 = fma(r13, (-50.000047683761295), 50.000047683761295)
			r13 = fma(r3, 1.5800000429153442, r15)
			r15 = (r12 * r11)
			r23 = fma(r3, 1.5800000429153442, r2)
			r3 = fma(r1, 2.0, (-0.01745329238474369))
			r1 = A.ScaleAttr[4]
			r2 = (r10 * r22)
			r21 = (r11 * r16)
			r11 = fma(r15, (-2.0), r12)
			r15 = A.ScaleAttr[2]
			r12 = (r3 * r10)
			r10 = (r6 * r13)
			r6 = fma(r2, (-2.0), r22)
			r2 = (r14 * r9)
			r22 = (r9 * r18)
			r9 = fma(r21, (-2.0), r16)
			r21 = (r4 + (-0.5))
			r4 = fma(r7, 6.2831840515136719, r6)
			r7 = fma(r2, (-2.0), r14)
			r2 = fma(r22, (-2.0), r18)
			r22 = (r5 + (-0.5))
			r5 = fma(r12, (-2.0), r3)
			r12 = fma(r21, 0, r9)
			r9 = fma(r22, 0, r2)
			r2 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r3 = fma(r5, r8, r4)
			r4 = fma(r11, r8, r12)
			r12 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r18 = (r23 * r15)
			r23 = fma(r7, r8, r9)
			K[8] = (r10 * D[3][2])
			r10 = cos(r3)
			r8 = sin(r3)
			r3 = sin(r4)
			K[14] = (r18 * D[3][3])
			r18 = cos(r4)
			r4 = sin(r23)
			r7 = cos(r23)
			r23 = (r17 * (-0.23446521317051744))
			r9 = exp2(r23)
			r23 = fma((-6.1531303535027346), r9, 6.1531303535027346)
			r9 = (0.0 - r23)
			r23 = (r17 + r9)
			r9 = (r23 * 6.6666677263049641)
			r23 = (r9 * 0.0030000000260770321)
			r9 = (r23 * 0)
			r15 = (r23 * (-1))
			r14 = (r23 * 0)
			r23 = (r17 * (-0.23446521317051744))
			r17 = exp2(r23)
			r23 = fma(r17, (-6.6666677263049641), 6.6666677263049641)
			r17 = A.EmtMat0Attr[1]
			r6 = A.EmtMat0Attr[2]
			r16 = A.EmtMat0Attr[3]
			r13 = A.EmtMat0Attr[4]
			r19 = fma(r23, r2, r9)
			r2 = A.EmtMat1Attr[1]
			r9 = A.EmtMat1Attr[2]
			r20 = A.EmtMat1Attr[3]
			r24 = A.EmtMat1Attr[4]
			r25 = (r3 * r4)
			K[7] = (r10 * r18)
			r26 = (r18 * r7)
			K[12] = (r10 * r7)
			K[15] = (0.0 - r8)
			r27 = (r18 * r4)
			r4 = A.EmtMat2Attr[1]
			r18 = A.EmtMat2Attr[2]
			r28 = A.EmtMat2Attr[3]
			r29 = A.EmtMat2Attr[4]
			r30 = (r3 * r7)
			K[11] = (r10 * r3)
			K[10] = fma(r8, r26, r25)
			r25 = fma(r23, r22, r15)
			r15 = fma(r19, r1, r12)
			r12 = (0.0 - r27)
			K[16] = fma(r8, r30, r12)
			r12 = fma(r23, r21, r14)
			r23 = fma(r25, r1, r11)
			r11 = (r15 * r17)
			r17 = fma(r12, r1, r5)
			r12 = (r15 * r2)
			r2 = fma(r23, r6, r11)
			r6 = (r15 * r4)
			r4 = fma(r23, r9, r12)
			r12 = fma(r17, r16, r2)
			r2 = fma(r23, r18, r6)
			r18 = fma(r17, r20, r4)
			K[9] = (r12 + r13)
			r12 = fma(r17, r28, r2)
			K[17] = (r18 + r24)
			K[13] = (r12 + r29)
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
			r3 = 1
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
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[14] * r5)
			r5 = (K[8] * r9)
			r9 = (r8 * K[15])
			r7 = (r8 * K[7])
			r6 = fma(r5, K[12], r9)
			r9 = (r8 * K[11])
			r8 = fma(r5, K[10], r7)
			r7 = (0.0 + r6)
			r6 = fma(r5, K[16], r9)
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
			r5 = (r8 + W[13][4])
			r8 = (K[9] + r7)
			r7 = (r6 + W[14][4])
			r6 = (K[17] + r5)
			r5 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r9 = (r8 * W[2][1])
			r11 = (K[13] + r7)
			r7 = (r8 * W[9][1])
			r12 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r10)
			r10 = fma(r6, W[2][2], r9)
			r9 = (r8 * W[3][1])
			r13 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r5)
			r5 = fma(r11, W[2][3], r10)
			r10 = fma(r6, W[3][2], r9)
			r9 = (r13 + W[0][4])
			r13 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r11, W[3][3], r10)
			r10 = (r9 * W[7][1])
			r14 = (r9 * W[6][1])
			r9 = (r12 + 0.30000001192092896)
			r12 = (r5 + W[3][4])
			r5 = fma(r6, W[9][2], r7)
			r7 = fma(r13, W[7][2], r10)
			r10 = fma(r13, W[6][2], r14)
			r13 = (r8 * W[11][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r11, W[9][3], r5)
			r5 = fma(r9, W[7][3], r7)
			r7 = fma(r9, W[6][3], r10)
			r10 = fma(r6, W[8][2], r14)
			r14 = fma(r6, W[11][2], r13)
			r6 = (r8 + W[9][4])
			r8 = fma(r12, W[7][4], r5)
			r5 = fma(r12, W[6][4], r7)
			r7 = (1.0 / r8)
			r8 = fma(r11, W[8][3], r10)
			r10 = fma(r11, W[11][3], r14)
			r14 = (r8 + W[8][4])
			r8 = (r10 + W[11][4])
			r10 = (r5 * r7)
			r5 = (r10 * r8)
			r2 = r14
			r4 = r6
			r1 = r5
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

